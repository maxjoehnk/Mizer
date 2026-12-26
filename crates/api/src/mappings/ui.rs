use crate::proto::ui::*;
use mizer_ui_api::table;

impl From<table::TableData> for TabularData {
    fn from(value: table::TableData) -> Self {
        Self {
            columns: value
                .columns
                .into_iter()
                .map(|c| c.label.into_owned())
                .collect(),
            rows: value.rows.into_iter().map(Row::from).collect(),
        }
    }
}

impl From<table::TableRow> for Row {
    fn from(row: table::TableRow) -> Self {
        Self {
            id: row.id,
            cells: row
                .cells
                .into_iter()
                .map(|c| c.content.to_string())
                .collect(),
            children: row.children.into_iter().map(Row::from).collect(),
        }
    }
}

impl From<mizer_node::IssueLevel> for IssueLevel {
    fn from(value: mizer_node::IssueLevel) -> Self {
        match value {
            mizer_node::IssueLevel::Info => Self::Info,
            mizer_node::IssueLevel::Warn => Self::Warning,
            mizer_node::IssueLevel::Error => Self::Error,
        }
    }
}

impl From<mizer_runtime::queries::IssueDetails> for IssueDetails {
    fn from(value: mizer_runtime::queries::IssueDetails) -> Self {
        Self {
            level: IssueLevel::from(value.level) as i32,
            message: value.message,
            node_path: value.path.map(|p| p.to_string()),
        }
    }
}
