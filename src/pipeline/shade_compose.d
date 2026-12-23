module dulse_gfx_preset.pipeline.shade_compose;

import dulse_sdl;
import dulse_runtime;

GraphicsContext create_pipeline_compose(
	ref GraphicsContext graphics_context,
	ref ComputePipeline compose_pipeline,
)
{
	graphics_context.create(compose_pipeline);
	//GpuComputePipelineCreateInfo pipeline_create_info;
	auto pipeline_create_info = ComputePipelineCreateInfo(
		graphics_context.shader_library.load("shade_compose.comp.spv"),
	);
	with (pipeline_create_info)
	{
		//num_readonly_storage_buffers = 0;
		num_samplers = 3;
		num_readwrite_storage_textures = 1;
		num_uniform_buffers = 0;
		threadcount_x = 8;
		threadcount_y = 8;
		threadcount_z = 1;
	}
	compose_pipeline
		.bind(pipeline_create_info)
		.create();
	return graphics_context;
}