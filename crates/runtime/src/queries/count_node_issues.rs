use mizer_commander::{Query, Ref};
use serde::{Deserialize, Serialize};
use mizer_node::{IssueLevel, NodePath};
use crate::Pipeline;

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct CountNodeIssuesQuery {
    pub node: NodePath,
}

impl<'a> Query<'a> for CountNodeIssuesQuery {
    type Dependencies = Ref<Pipeline>;
    type Result = CountIssuesResult;

    fn query(&self, pipeline: &Pipeline) -> anyhow::Result<Self::Result> {
        let result = pipeline.worker.get_node_issues(&self.node).into_iter().fold(CountIssuesResult::default(), |mut result, issue| {
            match issue.level() {
                IssueLevel::Info => result.infos += 1,
                IssueLevel::Warn => result.warnings += 1,
                IssueLevel::Error => result.errors += 1,
            }

            result
        });

        Ok(result)
    }
}

#[derive(Default, Debug, Clone, Deserialize, Serialize)]
pub struct CountIssuesResult {
    pub infos: u32,
    pub warnings: u32,
    pub errors: u32,
}
