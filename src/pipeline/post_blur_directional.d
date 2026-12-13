module dulse_gfx_preset.pipeline.post_blur_directional;

import dulse_sdl;
import dulse_runtime;

GraphicsContext create_pipeline_blur_directional(
	ref GraphicsContext graphics_context,
	ref ComputePipeline post_blur_pipeline,
)
{
	graphics_context.create(post_blur_pipeline);
	//GpuComputePipelineCreateInfo pipeline_create_info;
	auto pipeline_create_info = ComputePipelineCreateInfo(
		ShaderFile("post_blur_directional.comp", GpuShaderFormat.spirv)
	);
	with (pipeline_create_info)
	{
		//num_readonly_storage_buffers = 0;
		num_samplers = 2;
		num_readwrite_storage_textures = 1;
		num_uniform_buffers = 2;
		threadcount_x = 8;
		threadcount_y = 8;
		threadcount_z = 1;
	}
	post_blur_pipeline
		.bind(pipeline_create_info)
		.create();
	return graphics_context;
}
