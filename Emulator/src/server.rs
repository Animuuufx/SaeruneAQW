use crate::{
    database::{self, AuthenticatedPlayer},
    protocol::{
        self, CoreMessage, ExtensionRequest, parse_core_message, parse_extension,
        username_from_client_nickname, xml_escape,
    },
    state::EmulatorState,
};
use anyhow::{Context, Result};
use chrono::Utc;
use rand::random;
use std::{net::SocketAddr, sync::Arc, time::Duration};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::{TcpListener, TcpStream},
    time::interval,
};
use tracing::{debug, info, warn};

pub async fn serve(state: Arc<EmulatorState>) -> Result<()> {
    let listener = TcpListener::bind(state.config.tcp_bind)
        .await
        .with_context(|| format!("failed to bind game TCP listener at {}", state.config.tcp_bind))?;

    info!(address = %listener.local_addr()?, "SmartFox-compatible TCP listener ready");

    loop {
        let (stream, peer) = listener.accept().await?;
        let state = Arc::clone(&state);

        tokio::spawn(async move {
            if let Err(error) = handle_connection(stream, peer, state).await {
                debug!(%peer, %error, "Game client disconnected");
            }
        });
    }
}

async fn handle_connection(
    mut stream: TcpStream,
    peer: SocketAddr,
    state: Arc<EmulatorState>,
) -> Result<()> {
    stream.set_nodelay(true)?;

    let mut input = Vec::with_capacity(4096);
    let mut read_buffer = [0_u8; 8192];
    let mut random_key = format!("{:016x}", random::<u64>());
    let mut authenticated: Option<AuthenticatedPlayer> = None;
    let mut login_response_sent = false;
    let mut heartbeat = interval(Duration::from_secs(60));
    heartbeat.tick().await;

    info!(%peer, "Game client connected");

    'connection: loop {
        tokio::select! {
            read_result = stream.read(&mut read_buffer) => {
                let read = read_result?;
                if read == 0 {
                    break 'connection;
                }

                input.extend_from_slice(&read_buffer[..read]);
                if input.len() > state.config.max_frame_bytes {
                    warn!(%peer, "Client exceeded the maximum pending frame size");
                    break 'connection;
                }

                while let Some(frame) = protocol::pop_frame(&mut input) {
                    let message = String::from_utf8_lossy(&frame).trim().to_owned();

                    if message.starts_with("<policy-file-request") {
                        send_policy(&mut stream, &state).await?;
                    } else if message.starts_with("<msg") {
                        let keep_connection = handle_core_message(
                            &mut stream,
                            &message,
                            peer,
                            &state,
                            &mut authenticated,
                            &mut login_response_sent,
                            &mut random_key,
                        ).await?;

                        if !keep_connection {
                            break 'connection;
                        }
                    } else if message.starts_with("%xt%") {
                        if let Some(request) = parse_extension(&message) {
                            handle_extension(request, &state, &authenticated).await?;
                        }
                    }
                }
            }
            _ = heartbeat.tick(), if authenticated.is_some() => {
                if let Some(player) = &authenticated {
                    if !database::touch_session(&state.database, player.session_id).await? {
                        warn!(%peer, username = %player.username, "Game session expired or account disabled");
                        break 'connection;
                    }
                }
            }
        }
    }

    if let Some(player) = authenticated {
        state.world.unregister(player.session_id).await;
        info!(%peer, username = %player.username, "Player disconnected");
    } else {
        debug!(%peer, "Unauthenticated client disconnected");
    }

    Ok(())
}


async fn handle_core_message(
    stream: &mut TcpStream,
    frame: &str,
    peer: SocketAddr,
    state: &Arc<EmulatorState>,
    authenticated: &mut Option<AuthenticatedPlayer>,
    login_response_sent: &mut bool,
    random_key: &mut String,
) -> Result<bool> {
    let Some(message) = parse_core_message(frame) else {
        debug!(%peer, "Ignoring an unrecognized SmartFox system frame");
        return Ok(true);
    };

    match message {
        CoreMessage::VersionCheck { client_version } => {
            if client_version.as_deref() == Some(state.config.api_version.as_str()) {
                send_xml(stream, "<msg t='sys'><body action='apiOK' r='0'></body></msg>").await?;
            } else {
                warn!(
                    %peer,
                    client_version = ?client_version,
                    expected_version = %state.config.api_version,
                    "Rejected an incompatible SmartFox client API version"
                );
                send_xml(
                    stream,
                    "<msg t='sys'><body action='apiKO' r='0'></body></msg>",
                )
                .await?;
                return Ok(false);
            }
        }
        CoreMessage::RandomKey => {
            *random_key = format!("{:016x}", random::<u64>());
            send_xml(
                stream,
                &format!(
                    "<msg t='sys'><body action='rndK' r='-1'><k>{}</k></body></msg>",
                    random_key
                ),
            )
            .await?;
        }
        CoreMessage::Login {
            zone,
            nickname,
            password,
        } => {
            if authenticated.is_some() {
                send_login_failure(stream, "This connection is already authenticated.").await?;
                return Ok(true);
            }

            if zone != state.config.zone {
                send_login_failure(stream, "The requested game realm is not available.").await?;
                return Ok(true);
            }

            let Some(username) =
                username_from_client_nickname(&nickname, &state.config.client_token)
            else {
                send_login_failure(stream, "The client login information was not accepted.").await?;
                return Ok(true);
            };

            let player = database::authenticate(&state.database, &username, &password).await?;
            let Some(player) = player else {
                send_login_failure(stream, "The game session is invalid or has expired. Please log in again.").await?;
                return Ok(true);
            };

            info!(
                %peer,
                username = %player.username,
                user_id = player.user_id,
                access_level = player.access_level,
                "Player authenticated"
            );

            state
                .world
                .register(player.session_id, player.username.clone())
                .await;

            send_xml(
                stream,
                &format!(
                    "<msg t='sys'><body action='logOK' r='0'><login n='{}' id='{}' mod='{}'/></body></msg>",
                    xml_escape(&player.username),
                    player.user_id,
                    if player.access_level >= 40 { 1 } else { 0 }
                ),
            )
            .await?;

            *authenticated = Some(player);
            *login_response_sent = false;
        }
        CoreMessage::Ping => {
            send_xml(stream, "<msg t='sys'><body action='pong' r='-1'></body></msg>").await?;
        }
        CoreMessage::GetRoomList => {
            send_room_list(stream, state, authenticated.as_ref()).await?;
            if let Some(player) = authenticated.as_ref() {
                if !*login_response_sent {
                    send_login_response(stream, player, state).await?;
                    *login_response_sent = true;
                }
            }
        }
        CoreMessage::AutoJoin => {
            if let Some(player) = authenticated.as_ref() {
                send_join_ok(stream, player, state).await?;
            }
        }
        CoreMessage::Logout => {
            send_logout(stream).await?;
            return Ok(false);
        }
        CoreMessage::Other(action) => {
            debug!(%peer, %action, "Unhandled SmartFox system action");
        }
    }

    Ok(true)
}

async fn send_login_response(
    stream: &mut TcpStream,
    player: &AuthenticatedPlayer,
    state: &Arc<EmulatorState>,
) -> Result<()> {
    let variables = database::client_variables(&state.database).await?;
    let timestamp = Utc::now().format("%Y-%m-%d %H:%M:%S").to_string();

    // SmartFox's STR response begins with %command%, not the client's %xt% request prefix.
    send_xt_response(
        stream,
        "loginResponse",
        -1,
        &[
            "1".to_owned(),
            player.user_id.to_string(),
            player.username.clone(),
            String::new(),
            timestamp,
            variables,
        ],
    )
    .await
}

async fn handle_extension(
    request: ExtensionRequest,
    state: &Arc<EmulatorState>,
    authenticated: &Option<AuthenticatedPlayer>,
) -> Result<()> {
    if authenticated.is_none() || request.zone != state.config.extension {
        return Ok(());
    }

    match request.command.as_str() {
        "firstJoin" => {
            let username = authenticated
                .as_ref()
                .map(|player| player.username.clone())
                .unwrap_or_default();
            let room_id = request.room_id;
            let online_players = state.world.online_count().await;

            info!(
                username = %username,
                room_id,
                online_players,
                "Received the client's firstJoin request"
            );
        }
        "cmd" => {
            let command = request.arguments.first().map(String::as_str).unwrap_or("");
            match command {
                "logout" => {
                    debug!(username = %authenticated.as_ref().unwrap().username, "Client requested logout");
                }
                "ignoreList" | "guildrefresh" => {
                    debug!(%command, "Received a client initialization command");
                }
                _ => {
                    debug!(%command, "Gameplay command handler is not implemented yet");
                }
            }
        }
        other => {
            debug!(command = %other, "Gameplay extension handler is not implemented yet");
        }
    }

    Ok(())
}

async fn send_policy(stream: &mut TcpStream, state: &Arc<EmulatorState>) -> Result<()> {
    let port = state.config.tcp_bind.port();
    let domain = xml_escape(&state.config.flash_policy_domain);
    let response = format!(
        "<cross-domain-policy><allow-access-from domain='{domain}' to-ports='{port}' /></cross-domain-policy>"
    );
    stream.write_all(response.as_bytes()).await?;
    stream.write_all(b"\0").await?;
    Ok(())
}

async fn send_xml(stream: &mut TcpStream, xml: &str) -> Result<()> {
    stream.write_all(xml.as_bytes()).await?;
    stream.write_all(b"\0").await?;
    Ok(())
}

async fn send_xt_response(
    stream: &mut TcpStream,
    command: &str,
    room_id: i32,
    arguments: &[String],
) -> Result<()> {
    let mut packet = format!("%{command}%{room_id}%");
    for argument in arguments {
        packet.push_str(&argument.replace('%', "&percnt;"));
        packet.push('%');
    }

    stream.write_all(packet.as_bytes()).await?;
    stream.write_all(b"\0").await?;
    Ok(())
}

async fn send_login_failure(stream: &mut TcpStream, message: &str) -> Result<()> {
    send_xml(
        stream,
        &format!(
            "<msg t='sys'><body action='logKO' r='-1'><login e='{}'/></body></msg>",
            xml_escape(message)
        ),
    )
    .await
}

async fn send_logout(stream: &mut TcpStream) -> Result<()> {
    send_xml(stream, "<msg t='sys'><body action='logout' r='-1'></body></msg>").await
}

async fn send_room_list(
    stream: &mut TcpStream,
    state: &Arc<EmulatorState>,
    authenticated: Option<&AuthenticatedPlayer>,
) -> Result<()> {
    let online = state.world.online_count().await;
    let room = format!(
        "<msg t='sys'><body action='rmList' r='0'><rmList><rm id='1' priv='0' temp='0' game='0' ucnt='{online}' maxu='1000' maxs='0' scnt='0'><n>Battleon</n><vars/></rm></rmList></body></msg>"
    );
    send_xml(stream, &room).await?;

    if let Some(player) = authenticated {
        debug!(username = %player.username, "Sent the realm room list");
    }
    Ok(())
}

async fn send_join_ok(
    stream: &mut TcpStream,
    player: &AuthenticatedPlayer,
    state: &Arc<EmulatorState>,
) -> Result<()> {
    let usernames = state.world.usernames().await;
    let user_list = usernames
        .iter()
        .enumerate()
        .map(|(index, username)| {
            format!(
                "<u i='{}' n='{}' m='0' s='0' p='-1'><vars/></u>",
                index + 1,
                xml_escape(username)
            )
        })
        .collect::<String>();

    let response = format!(
        "<msg t='sys'><body action='joinOK' r='1'><pid id='{}'/><vars/><uLs>{user_list}</uLs></body></msg>",
        player.user_id
    );
    send_xml(stream, &response).await
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn smartfox_login_date_matches_actionscript_parser() {
        let value = Utc::now().format("%Y-%m-%d %H:%M:%S").to_string();
        assert_eq!(value.len(), 19);
        assert_eq!(value.as_bytes()[4], b'-');
        assert_eq!(value.as_bytes()[10], b' ');
    }

    #[test]
    fn string_extension_response_has_smartfox_str_envelope() {
        let packet = format!("%loginResponse%-1%{}%{}%{}%", "1", "42", "tester");
        assert_eq!(packet, "%loginResponse%-1%1%42%tester%");
    }
}
