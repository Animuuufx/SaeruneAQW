use std::str;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CoreMessage {
    VersionCheck { client_version: Option<String> },
    RandomKey,
    Login {
        zone: String,
        nickname: String,
        password: String,
    },
    Ping,
    GetRoomList,
    AutoJoin,
    Logout,
    Other(String),
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ExtensionRequest {
    pub zone: String,
    pub command: String,
    pub room_id: i32,
    pub arguments: Vec<String>,
}

pub fn parse_core_message(frame: &str) -> Option<CoreMessage> {
    let body_start = frame.find("<body")?;
    let body_end = frame[body_start..].find('>')? + body_start;
    let body_tag = &frame[body_start..=body_end];
    let action = attribute(body_tag, "action")?;

    match action.as_str() {
        "verChk" => {
            let version = frame
                .find("<ver")
                .and_then(|start| {
                    let end = frame[start..].find('>')? + start;
                    attribute(&frame[start..=end], "v")
                });
            Some(CoreMessage::VersionCheck {
                client_version: version,
            })
        }
        "rndK" => Some(CoreMessage::RandomKey),
        "ping" => Some(CoreMessage::Ping),
        "getRmList" => Some(CoreMessage::GetRoomList),
        "autoJoin" => Some(CoreMessage::AutoJoin),
        "logout" => Some(CoreMessage::Logout),
        "login" => {
            let login_start = frame.find("<login")?;
            let login_end = frame[login_start..].find('>')? + login_start;
            let login_tag = &frame[login_start..=login_end];

            Some(CoreMessage::Login {
                zone: attribute(login_tag, "z")?,
                nickname: element_text(frame, "nick")?,
                password: element_text(frame, "pword")?,
            })
        }
        other => Some(CoreMessage::Other(other.to_owned())),
    }
}

pub fn parse_extension(frame: &str) -> Option<ExtensionRequest> {
    let frame = frame.trim_matches(char::from(0)).trim();
    let frame = frame.strip_suffix('\0').unwrap_or(frame);
    if !frame.starts_with("%xt%") {
        return None;
    }

    let parts: Vec<&str> = frame.trim_matches('%').split('%').collect();
    if parts.len() < 4 || parts[0] != "xt" {
        return None;
    }

    let room_id = parts[3].parse::<i32>().ok()?;
    Some(ExtensionRequest {
        zone: parts[1].to_owned(),
        command: parts[2].to_owned(),
        room_id,
        arguments: parts[4..].iter().map(|part| (*part).to_owned()).collect(),
    })
}

pub fn username_from_client_nickname(nickname: &str, client_token: &str) -> Option<String> {
    let mut parts = nickname.split('~');
    if parts.next()? != client_token {
        return None;
    }

    let username = parts.next()?.trim();
    if username.is_empty()
        || username.len() > 24
        || !username
            .chars()
            .all(|character| character.is_ascii_alphanumeric() || character == '_')
    {
        return None;
    }

    Some(username.to_ascii_lowercase())
}

pub fn pop_frame(buffer: &mut Vec<u8>) -> Option<Vec<u8>> {
    while buffer.first().is_some_and(|byte| {
        matches!(*byte, 0 | b'\r' | b'\n' | b' ' | b'\t')
    }) {
        buffer.remove(0);
    }

    if buffer.is_empty() {
        return None;
    }

    if buffer.starts_with(b"<policy-file-request") {
        let end = buffer.iter().position(|byte| *byte == b'>')? + 1;
        return Some(buffer.drain(..end).collect());
    }

    if buffer.starts_with(b"<msg") {
        let marker = b"</msg>";
        let end = find_subslice(buffer, marker)? + marker.len();
        let frame = buffer.drain(..end).collect();

        if buffer.first() == Some(&0) {
            buffer.drain(..1);
        }

        return Some(frame);
    }

    if buffer.starts_with(b"%xt%") {
        if let Some(end) = buffer.iter().position(|byte| *byte == 0) {
            let frame = buffer.drain(..end).collect();
            buffer.drain(..1);
            return Some(frame);
        }

        // firstJoin is the argument-free request sent after the initial login response.
        let text = str::from_utf8(buffer).ok()?;
        if text.ends_with('%') {
            let parsed = parse_extension(text)?;
            if parsed.command == "firstJoin" && parsed.arguments.is_empty() {
                let end = buffer.len();
                return Some(buffer.drain(..end).collect());
            }
        }
    }

    None
}

pub fn xml_escape(value: &str) -> String {
    value
        .replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace("\"", "&quot;")
        .replace("'", "&apos;")
}

fn attribute(tag: &str, name: &str) -> Option<String> {
    let bytes = tag.as_bytes();
    let mut cursor = 0;

    while cursor < bytes.len() {
        while cursor < bytes.len()
            && (bytes[cursor].is_ascii_whitespace() || bytes[cursor] == b'<')
        {
            cursor += 1;
        }

        let key_start = cursor;
        while cursor < bytes.len()
            && (bytes[cursor].is_ascii_alphanumeric()
                || bytes[cursor] == b'_'
                || bytes[cursor] == b'-')
        {
            cursor += 1;
        }

        if key_start == cursor {
            cursor += 1;
            continue;
        }

        let key = &tag[key_start..cursor];
        while cursor < bytes.len() && bytes[cursor].is_ascii_whitespace() {
            cursor += 1;
        }

        if cursor >= bytes.len() {
            return None;
        }
        if bytes[cursor] != b'=' {
            if bytes[cursor] == b'>' || bytes[cursor] == b'/' {
                return None;
            }
            continue;
        }
        cursor += 1;

        while cursor < bytes.len() && bytes[cursor].is_ascii_whitespace() {
            cursor += 1;
        }
        if cursor >= bytes.len() {
            return None;
        }

        let quote = bytes[cursor];
        if quote != b'\'' && quote != b'"' {
            return None;
        }
        cursor += 1;
        let value_start = cursor;

        while cursor < bytes.len() && bytes[cursor] != quote {
            cursor += 1;
        }
        if cursor >= bytes.len() {
            return None;
        }

        if key == name {
            return Some(decode_entities(&tag[value_start..cursor]));
        }
        cursor += 1;
    }

    None
}

fn element_text(xml: &str, name: &str) -> Option<String> {
    let opening = format!("<{name}>");
    let closing = format!("</{name}>");
    let start = xml.find(&opening)? + opening.len();
    let end = xml[start..].find(&closing)? + start;
    let mut value = xml[start..end].trim().to_owned();

    if value.starts_with("<![CDATA[") && value.ends_with("]]>") {
        value = value[9..value.len() - 3].to_owned();
    } else {
        value = decode_entities(&value);
    }

    Some(value)
}

fn decode_entities(value: &str) -> String {
    value
        .replace("&lt;", "<")
        .replace("&gt;", ">")
        .replace("&quot;", "\"")
        .replace("&apos;", "'")
        .replace("&amp;", "&")
}

fn find_subslice(haystack: &[u8], needle: &[u8]) -> Option<usize> {
    haystack.windows(needle.len()).position(|window| window == needle)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn parses_the_bundled_smartfox_157_version_check() {
        let frame = "<msg t='sys'><body action='verChk' r='0'><ver v='157' rs='1' /></body></msg>";
        assert_eq!(
            parse_core_message(frame),
            Some(CoreMessage::VersionCheck {
                client_version: Some("157".to_owned()),
            })
        );
    }

    #[test]
    fn parses_login_and_cdata_credentials() {
        let frame = "<msg t='sys'><body action='login' r='0'><login z='zone_master'><nick><![CDATA[SPIDER#0001~tester~5.33]]></nick><pword><![CDATA[token-123]]></pword></login></body></msg>";

        assert_eq!(
            parse_core_message(frame),
            Some(CoreMessage::Login {
                zone: "zone_master".to_owned(),
                nickname: "SPIDER#0001~tester~5.33".to_owned(),
                password: "token-123".to_owned(),
            })
        );
    }

    #[test]
    fn extracts_the_account_name_from_the_client_login_name() {
        assert_eq!(
            username_from_client_nickname("SPIDER#0001~Tester_01~5.33", "SPIDER#0001"),
            Some("tester_01".to_owned())
        );
        assert_eq!(
            username_from_client_nickname("wrong~Tester~5.33", "SPIDER#0001"),
            None
        );
    }

    #[test]
    fn parses_the_clients_string_extension_request() {
        let packet = parse_extension("%xt%zm%firstJoin%1%");
        assert_eq!(
            packet,
            Some(ExtensionRequest {
                zone: "zm".to_owned(),
                command: "firstJoin".to_owned(),
                room_id: 1,
                arguments: vec![],
            })
        );
    }

    #[test]
    fn waits_for_a_complete_xml_message() {
        let mut bytes = b"<msg t='sys'><body action='verChk'".to_vec();
        assert!(pop_frame(&mut bytes).is_none());

        bytes.extend_from_slice(b" r='0'></body></msg>\0");
        let frame = pop_frame(&mut bytes).unwrap();

        assert_eq!(
            String::from_utf8(frame).unwrap(),
            "<msg t='sys'><body action='verChk' r='0'></body></msg>"
        );
        assert!(bytes.is_empty());
    }
}
