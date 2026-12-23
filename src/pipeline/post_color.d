module dulse_gfx_preset.pipeline.post_color;

import dulse_sdl;
import dulse_runtime;

GraphicsContext create_pipeline_post_color(
	ref GraphicsContext graphics_context,
	ref ComputePipeline post_color_pipeline,
)
{
	graphics_context.create(post_color_pipeline);
	//GpuComputePipelineCreateInfo pipeline_create_info;
	auto pipeline_create_info = ComputePipelineCreateInfo(
		graphics_context.shader_library.load("post_color.comp.spv"),
	);
	with (pipeline_create_info)
	{
		//num_readonly_storage_buffers = 0;
		num_samplers = 1;
		num_readwrite_storage_textures = 1;
		num_uniform_buffers = 3;
		threadcount_x = 8;
		threadcount_y = 8;
		threadcount_z = 1;
	}
	post_color_pipeline
		.bind(pipeline_create_info)
		.create();
	return graphics_context;
}
