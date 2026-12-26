use mizer_module::{Inject, ProcessingContext, Processor, ProcessorPriorities};

use crate::{WgpuContext, WgpuPipeline};

pub struct WgpuPipelineProcessor;

impl Processor for WgpuPipelineProcessor {
    fn priorities(&self) -> ProcessorPriorities {
        ProcessorPriorities {
            process: 100,
            post_process: 100,
            ..Default::default()
        }
    }

    fn process(&mut self, context: &mut dyn ProcessingContext) {
        profiling::scope!("WgpuPipelineProcessor::process");
        let injector = context.injector_mut();
        let pipeline = injector.get::<WgpuPipeline>().unwrap();
        let wgpu_context = injector.get::<WgpuContext>().unwrap();

        pipeline.render(wgpu_context);
        pipeline.map_buffers(wgpu_context);
    }

    fn post_process(&mut self, context: &mut dyn ProcessingContext) {
        profiling::scope!("WgpuPipelineProcessor::post_process");
        let pipeline = context.injector_mut().inject::<WgpuPipeline>();

        pipeline.cleanup();
    }
}
