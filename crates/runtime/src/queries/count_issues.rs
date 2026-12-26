use mizer_commander::{Query, Ref};
use serde::{Deserialize, Serialize};
use mizer_node::{IssueLevel, IssuesStorage};
use crate::Pipeline;

#[derive(Debug, Clone, Deserialize, Serialize)]
pub struct CountIssuesQuery;

impl<'a> Query<'a> for CountIssuesQuery {
    type Dependencies = (Ref<Pipeline>, Ref<IssuesStorage>);
    type Result = CountIssuesResult;

    fn query(&self, (pipeline, issues_storage): (&Pipeline, &IssuesStorage)) -> anyhow::Result<Self::Result> {
        let result = pipeline.worker.list_issues().chain(issues_storage.iter()).fold(CountIssuesResult::default(), |mut result, issue| {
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
