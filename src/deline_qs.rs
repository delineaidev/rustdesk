// DELine custom builds configured when they are built: QuickSupport (a branded,
// incoming-only client for customers) and the technician controller (an
// outgoing-only client with the MCP server, built from rustdesk/rustdesk#16470).
//
// DELINE_QS_CONFIG is read at compile time and never stored in the repository.
// Without it this module does nothing and the client behaves like upstream.
//
//   {
//     "app-name": "DELine-QuickSupport",
//     "hard-settings": {"conn-type": "incoming", "disable-settings": "Y"},
//     "override-settings": {"custom-rendezvous-server": "...", "key": "..."},
//     "override-local-settings": {},
//     "builtin-settings": {"deline-support-email": "..."}
//   }

use hbb_common::{config, log};
use serde_json::Value;
use std::{collections::HashMap, sync::RwLock};

pub fn apply() {
    if let Some(raw) = option_env!("DELINE_QS_CONFIG") {
        apply_json(raw);
    }
}

fn apply_json(raw: &str) {
    let Ok(Value::Object(mut data)) = serde_json::from_str(raw) else {
        log::error!("DELINE_QS_CONFIG is not a JSON object");
        return;
    };
    if let Some(Value::String(name)) = data.remove("app-name") {
        *config::APP_NAME.write().unwrap() = name;
    }
    fill(&config::HARD_SETTINGS, data.remove("hard-settings"));
    fill(&config::OVERWRITE_SETTINGS, data.remove("override-settings"));
    fill(&config::OVERWRITE_LOCAL_SETTINGS, data.remove("override-local-settings"));
    fill(&config::BUILTIN_SETTINGS, data.remove("builtin-settings"));
}

fn fill(map: &RwLock<HashMap<String, String>>, value: Option<Value>) {
    let Some(Value::Object(entries)) = value else {
        return;
    };
    let mut map = map.write().unwrap();
    for (k, v) in entries {
        if let Value::String(v) = v {
            map.insert(k, v);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn fill_copies_string_values_only() {
        let map = RwLock::new(HashMap::new());
        fill(
            &map,
            serde_json::from_str(r#"{"conn-type": "incoming", "n": 1, "x": null}"#).ok(),
        );
        let map = map.read().unwrap();
        assert_eq!(map.get("conn-type").map(String::as_str), Some("incoming"));
        assert_eq!(map.len(), 1);
    }

    #[test]
    fn fill_ignores_missing_or_non_object_sections() {
        let map = RwLock::new(HashMap::new());
        fill(&map, None);
        fill(&map, Some(Value::String("incoming".to_owned())));
        assert!(map.read().unwrap().is_empty());
    }
}
