package aqworlds.admin;

import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;

import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.OutputStreamWriter;
import java.lang.reflect.Method;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.ServerSocket;
import java.net.Socket;
import java.net.SocketException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardOpenOption;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/** Private loopback control endpoint for the Saerune Windows control panel. */
public final class AdminControlServer implements Runnable {
    public static final int PORT = 5593;
    private static final int MAX_MESSAGE_LENGTH = 1000;

    private final World world;
    private final ExtensionHelper helper;
    private final Object refreshLock = new Object();

    private volatile boolean running;
    private ServerSocket serverSocket;
    private String controlKey;
    private volatile boolean shutdownRequested;

    public AdminControlServer(World world, ExtensionHelper helper) {
        this.world = world;
        this.helper = helper;
    }

    public synchronized void start() {
        if (running) return;
        try {
            controlKey = loadOrCreateControlKey();
            serverSocket = new ServerSocket();
            serverSocket.setReuseAddress(true);
            serverSocket.bind(new InetSocketAddress(InetAddress.getByName("127.0.0.1"), PORT), 8);
            running = true;

            Thread thread = new Thread(this, "Saerune-Admin-Control");
            thread.setDaemon(true);
            thread.start();
            SmartFoxServer.log.info("Saerune local admin control listening on 127.0.0.1:" + PORT);
        } catch (Exception ex) {
            running = false;
            SmartFoxServer.log.severe("Could not start Saerune admin control: " + ex.getMessage());
            closeServerSocket();
        }
    }

    public synchronized void stop() {
        running = false;
        closeServerSocket();
    }

    @Override
    public void run() {
        while (running) {
            try {
                Socket socket = serverSocket.accept();
                socket.setSoTimeout(5000);
                handleClient(socket);
            } catch (SocketException ex) {
                if (running) SmartFoxServer.log.warning("Admin control socket closed: " + ex.getMessage());
                break;
            } catch (Exception ex) {
                if (running) SmartFoxServer.log.warning("Admin control request failed: " + ex.getMessage());
            }
        }
    }

    private void handleClient(Socket socket) {
        try (Socket client = socket;
             BufferedReader reader = new BufferedReader(new InputStreamReader(client.getInputStream(), StandardCharsets.US_ASCII));
             BufferedWriter writer = new BufferedWriter(new OutputStreamWriter(client.getOutputStream(), StandardCharsets.US_ASCII))) {

            String line = reader.readLine();
            if (line == null || line.length() > 4096) {
                writeResponse(writer, "ERR|invalid-request");
                return;
            }

            String[] parts = line.split("\\|", 3);
            if (parts.length < 2 || !isValidKey(parts[0])) {
                writeResponse(writer, "ERR|unauthorized");
                return;
            }

            String command = parts[1].trim().toUpperCase();
            String payload = parts.length >= 3 ? decodePayload(parts[2]) : "";

            try {
                switch (command) {
                    case "PING":
                        writeResponse(writer, "OK|RUNNING|" + world.zone.getUserCount());
                        break;
                    case "BROADCAST":
                        broadcast(payload);
                        writeResponse(writer, "OK|BROADCAST-SENT");
                        break;
                    case "REFRESH":
                        refreshData(payload);
                        writeResponse(writer, "OK|REFRESHED|" + payload);
                        break;
                    case "SHUTDOWN":
                        writeResponse(writer, "OK|SHUTDOWN-STARTED");
                        startShutdown(false);
                        break;
                    case "RESTART":
                        writeResponse(writer, "OK|RESTART-STARTED");
                        startShutdown(true);
                        break;
                    default:
                        writeResponse(writer, "ERR|unknown-command");
                        break;
                }
            } catch (Exception ex) {
                String message = ex.getMessage() == null ? "request-failed" : ex.getMessage();
                writeResponse(writer, "ERR|" + message.replace('|', '/').replace('\r', ' ').replace('\n', ' '));
            }
        } catch (Exception ex) {
            SmartFoxServer.log.warning("Admin control client error: " + ex.getMessage());
        }
    }

    private void broadcast(String message) {
        String value = message == null ? "" : message.trim();
        if (value.length() == 0) throw new IllegalArgumentException("Broadcast message cannot be empty.");
        if (value.length() > MAX_MESSAGE_LENGTH) throw new IllegalArgumentException("Broadcast message is too long.");
        world.sendServerMessage(escapeHtml(value));
        SmartFoxServer.log.info("[ADMIN CONTROL] Broadcast sent.");
    }

    private void refreshData(String type) {
        String value = type == null ? "" : type.trim().toLowerCase();
        if (!("all".equals(value) || "achievement".equals(value) || "item".equals(value)
                || "map".equals(value) || "quest".equals(value) || "shop".equals(value)
                || "enhshop".equals(value) || "setting".equals(value))) {
            throw new IllegalArgumentException("Unsupported refresh type: " + value);
        }

        synchronized (refreshLock) {
            SmartFoxServer.log.info("[ADMIN CONTROL] Refreshing cached database objects: " + value);
            world.retrieveDatabaseObject(value);
            SmartFoxServer.log.info("[ADMIN CONTROL] Cached database objects refreshed: " + value);
        }
    }

    private synchronized void startShutdown(final boolean restart) {
        if (shutdownRequested) return;
        shutdownRequested = true;
        Thread thread = new Thread(new Runnable() {
            @Override
            public void run() {
                try {
                    String action = restart ? "restarting" : "shutting down";
                    for (int seconds = 5; seconds > 0; seconds--) {
                        world.sendServerMessage("Saerune is " + action + " in " + seconds
                                + " second" + (seconds == 1 ? "" : "s") + ". Please finish what you are doing.");
                        Thread.sleep(1000L);
                    }

                    world.send(new String[]{"logoutWarning", "", "60"}, world.zone.getChannelList());
                    world.shutdown();
                    Thread.sleep(1500L);

                    if (restart) {
                        SmartFoxServer.log.warning("[ADMIN CONTROL] Restart requested.");
                        Method rebootMethod = helper.getClass().getMethod("rebootServer");
                        rebootMethod.invoke(helper);
                        return;
                    }

                    SmartFoxServer.log.warning("[ADMIN CONTROL] Shutdown requested.");
                    System.exit(0);
                } catch (Exception ex) {
                    SmartFoxServer.log.severe("Admin control " + (restart ? "restart" : "shutdown")
                            + " failed: " + ex.getMessage());
                    if (restart) {
                        try {
                            Runtime.getRuntime().exec(new String[]{"cmd", "/c", "start", "start.bat"});
                        } catch (IOException restartError) {
                            SmartFoxServer.log.severe("Restart fallback failed: " + restartError.getMessage());
                        }
                    }
                    System.exit(1);
                }
            }
        }, restart ? "Saerune-Admin-Restart" : "Saerune-Admin-Shutdown");
        thread.setDaemon(false);
        thread.start();
    }

    private String loadOrCreateControlKey() throws IOException {
        Path keyPath = Paths.get("conf", "admin-control.key");
        Path parent = keyPath.getParent();
        if (parent != null) Files.createDirectories(parent);

        if (Files.exists(keyPath)) {
            String existing = new String(Files.readAllBytes(keyPath), StandardCharsets.US_ASCII).trim();
            if (existing.length() >= 48) return existing;
            throw new IOException("The existing admin-control.key is invalid. Remove it with the server stopped to create a new key.");
        }

        byte[] random = new byte[32];
        new SecureRandom().nextBytes(random);
        StringBuilder key = new StringBuilder(64);
        for (byte value : random) key.append(String.format("%02x", value & 0xff));

        try {
            Files.write(keyPath, key.toString().getBytes(StandardCharsets.US_ASCII),
                    StandardOpenOption.CREATE_NEW, StandardOpenOption.WRITE);
        } catch (java.nio.file.FileAlreadyExistsException ignored) {
            return new String(Files.readAllBytes(keyPath), StandardCharsets.US_ASCII).trim();
        }
        return key.toString();
    }

    private boolean isValidKey(String supplied) {
        if (supplied == null || controlKey == null) return false;
        return MessageDigest.isEqual(controlKey.getBytes(StandardCharsets.US_ASCII),
                supplied.getBytes(StandardCharsets.US_ASCII));
    }

    private String decodePayload(String encoded) {
        if (encoded == null || encoded.length() == 0) return "";
        return new String(Base64.getDecoder().decode(encoded), StandardCharsets.UTF_8);
    }

    private void writeResponse(BufferedWriter writer, String response) throws IOException {
        writer.write(response);
        writer.newLine();
        writer.flush();
    }

    private String escapeHtml(String value) {
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    private void closeServerSocket() {
        if (serverSocket != null) {
            try {
                serverSocket.close();
            } catch (IOException ignored) {
            }
            serverSocket = null;
        }
    }
}