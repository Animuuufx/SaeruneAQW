/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.tasks;

import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;

/**
 *
 * @author Mystical
 */
public class Shutdown implements Runnable, CancellableTask {

    private World world;
    private User user;
    private ScheduledFuture<?> running;
    private boolean cancelled;

    public Shutdown(World world, User user) {
        this.world = world;
        this.user = user;
        this.cancelled = false;
    }

    @Override
    public void run() {
        try {
            for (int i = 5; i > 0; i--)
            {
                if (cancelled)
                {
                    world.shutdown = null;
                    System.out.println("Shutdown task was cancelled. 1");
                    return;
                }

                world.send(new String[]{ (i == 5 ? "server" : "warning"), "Server shutting down in " + i + " minutes. Please logout to prevent data loss." }, world.zone.getChannelList());
                Thread.sleep(TimeUnit.MINUTES.toMillis(1));
            }

            this.world.send(new String[]{"logoutWarning", "", "60"}, world.zone.getChannelList());
            this.world.shutdown();
            Thread.sleep(TimeUnit.SECONDS.toMillis(2));
            SmartFoxServer.getInstance().halt(this.user);
            System.exit(0);
        } catch (InterruptedException ignored) { }
    }

    @Override
    public void cancel() {
        cancelled = true;
        running.cancel(false);
    }

    @Override
    public void setRunning(ScheduledFuture<?> running) {
        this.running = running;
    }
}
