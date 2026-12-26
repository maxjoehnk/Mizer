use mizer_fixtures::manager::FixtureManager;
use mizer_module::*;

use crate::sequencer::Sequencer;
use crate::EffectEngine;

#[derive(Debug)]
pub(crate) struct SequenceProcessor;

impl Processor for SequenceProcessor {
    #[tracing::instrument]
    fn process(&mut self, context: &mut dyn ProcessingContext) {
        profiling::scope!("SequenceProcessor::process");
        let sequencer = context.injector().get::<Sequencer>().unwrap();
        let fixture_manager = context.injector()
            .get::<FixtureManager>()
            .expect("sequencer requires fixtures");
        let effect_engine = context.injector().get::<EffectEngine>().unwrap();
        sequencer.run_sequences(fixture_manager, effect_engine, context.master_clock());
    }
}
