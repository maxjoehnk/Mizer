use crate::Pipeline;
use mizer_commander::{Query, Ref};
use mizer_node::{IssueLevel, IssuesStorage, NodePath};
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct ListIssuesQuery;

impl<'a> Query<'a> for ListIssuesQuery {
    type Dependencies = (Ref<Pipeline>, Ref<IssuesStorage>);
    type Result = Vec<IssueDetails>;

    fn query(&self, (pipeline, issues): (&Pipeline, &IssuesStorage)) -> anyhow::Result<Self::Result> {
        let node_issues = pipeline
            .worker
            .list_node_issues()
            .map(|(path, issue)| IssueDetails {
                path: Some(path.clone()),
                message: issue.to_string(),
                level: issue.level(),
            });
        let global_issues = issues.iter()
            .map(|issue| IssueDetails {
                path: None,
                message: issue.to_string(),
                level: issue.level(),
            });

        Ok(node_issues.chain(global_issues).collect())
    }
}

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct IssueDetails {
    pub path: Option<NodePath>,
    pub message: String,
    pub level: IssueLevel,
}
