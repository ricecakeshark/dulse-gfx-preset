module dulse_gfx_preset.pipeline.defer_texture_pipeline;

import dulse_gfx_preset.texture;
import dulse_core;
import dulse_sdl;
import dulse_runtime;

import std.path : buildPath;

GraphicsContext create_pipeline_defer_texture(
	ref GraphicsContext graphics_context,
	ref GraphicsPipeline defer_pipeline,
)
{
	GpuVertexShader vertex_shader;
	GpuFragmentShader fragment_shader;

	graphics_context.create(defer_pipeline, vertex_shader, fragment_shader);
	vertex_shader.create(
		graphics_context.shader_library.load("defer_texture.vert.spv"),
		GpuShaderArguments(0, 2, 0, 0),
	);
	fragment_shader.create(
		graphics_context.shader_library.load("defer_texture.frag.spv"),
		GpuShaderArguments(1, 2, 0, 0),
	);
	// Defer Pipeline
	GraphicsPipelineCreateInfo defer_pipeline_info;
	defer_pipeline_info.vertex_shader = vertex_shader;
	defer_pipeline_info.fragment_shader = fragment_shader;
	with (defer_pipeline_info)
	{
		vertex_input_state = GpuVertexInputState(
			[
			vertex_buffer_description!(float[3], float[3], float[2])
		],
			vertex_attributes!(float[3], float[3], float[2])(0),
		);
		primitive_type = GpuPrimitiveType.triangle_list;
		rasterizer_state = GpuRasterizerState(
			GpuFillMode.fill,
			GpuCullMode.back,
			GpuFrontFace.counter_clockwise,
		);
		depth_stencil_state = GpuDepthStencilState(
			GpuCompareOp.less,
			GpuStencilOpState.init,
			GpuStencilOpState.init,
			0u, 0u,
			true, true, false,
		);
		target_info = GraphicsPipelineTargetInfo(
			[
			GpuColorTargetDescription(
				graphics_context.preset.albedo.format,
			),
			GpuColorTargetDescription(
				graphics_context.preset.normal.format,
			),
			GpuColorTargetDescription(
				graphics_context.preset.material.format,
			),
			GpuColorTargetDescription(
				graphics_context.preset.entity.format,
			),
		], graphics_context.preset.depth.format,
		);
	}
	defer_pipeline
		.bind(defer_pipeline_info)
		.create();
	return graphics_context;
}
