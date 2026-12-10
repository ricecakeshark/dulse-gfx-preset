#version 460
#extension GL_EXT_scalar_block_layout : enable

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D depth_texture;
layout(set = 0, binding = 1) uniform sampler2D input_texture;

layout(set = 1, binding = 0, rgba16f) uniform writeonly image2D render_image;

// Uniform
layout(std430, set = 2, binding = 0) uniform BlurConfig
{
	float angle;
	float interval;
	int samples;
	int lines;
} config;

layout(std430, set = 2, binding = 1) uniform View
{
	layout(row_major) mat4 mat_view_proj;
	layout(row_major) mat4 mat_inv_view_proj;
	vec3 vec_pos;
} view;

//vec3 reconstruct_world_pos(const in ivec2 pos, const in float depth);
bool is_in_texture(const in ivec2 pos);

#define MAX_SAMPLE_PER_LINE 8
#define MAX_SAMPLING_LINE 8

void main()
{
	const ivec2 image_size = imageSize(render_image);
	const ivec2 screen_pos = ivec2(gl_GlobalInvocationID.xy);
	const vec2 screen_uv = (vec2(screen_pos) + 0.5) / vec2(image_size);
	if(!is_in_texture(screen_pos))
	{
		return;
	}
	const int blur_samples = clamp(config.samples, 0, MAX_SAMPLE_PER_LINE);
	const int blur_lines = clamp(config.lines, 0, MAX_SAMPLING_LINE);
	// read texture first
	vec4 blur_color = texture(input_texture, screen_uv);
	float weight_sum = 1.0;
	// calc blured color
	for(int _line = 0; _line < blur_lines; ++_line)
	{
		const float _radian = radians(config.angle) + radians(360) * _line / blur_lines;
		const vec2 blur_step = vec2(cos(_radian), sin(_radian)) * config.interval / image_size;
		for(int i = 1; i <= blur_samples; ++i)
		{
			const float blur_strength = 1.0 - (float(i) / float(blur_samples + 1));
			weight_sum += blur_strength;
			blur_color += texture(input_texture, screen_uv + blur_step * i)
			 * blur_strength;
		}
	}
	imageStore(render_image, screen_pos, blur_color / weight_sum);
	return;
}

bool is_in_texture(const in ivec2 pos)
{
	if(
		pos.x < 0
		|| pos.x >= imageSize(render_image).x
		|| pos.y < 0
		|| pos.y >= imageSize(render_image).y
	){
		return false;
	}
	return true;
}
