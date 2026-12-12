#version 460
#extension GL_EXT_scalar_block_layout : enable

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
// read
layout(set = 0, binding = 0) uniform sampler2D depth_texture;
layout(set = 0, binding = 1) uniform sampler2D normal_texture;
layout(set = 0, binding = 2) uniform isampler2D entity_texture;
// write
layout(set = 1, binding = 0, rgba8) uniform restrict writeonly image2D edge_image;

bool is_edge_entity(const in ivec2 screen_pos);
float strength_normal(const in ivec2 screen_pos);
float slope_depth(const in ivec2 screen_pos);
bool is_valid_normal(const in vec3 normal);
bool is_in_texture(const in ivec2 normal);

const ivec2 offsets[9] = ivec2[](
	ivec2(-1, -1),ivec2(0, -1),ivec2(+1, -1),
	ivec2(-1, 0),ivec2(0, 0),ivec2(+1, 0),
	ivec2(-1, +1),ivec2(0, +1),ivec2(+1, +1)
);

const float weights[9] = float[](
	+1.0, +1.0, +1.0,
	+1.0, -8.0, +1.0,
	+1.0, +1.0, +1.0
);

void main()
{
	const vec2 image_size = imageSize(edge_image);
	const ivec2 screen_pos = ivec2(gl_GlobalInvocationID.xy);
	if(!is_in_texture(screen_pos))
	{
		return;
	}
	
	const vec4 draw_color = vec4(
		is_edge_entity(screen_pos) ? 1.0 : 0.0, 
		strength_normal(screen_pos), 
		slope_depth(screen_pos),
		1.0
	);
	imageStore(edge_image, screen_pos, draw_color);
}

bool is_edge_entity(const in ivec2 screen_pos)
{
	const int entity_id = texelFetch(entity_texture, screen_pos, 0)[0];
	for(int count = 0; count < offsets.length(); ++count)
	{
		if(count == 4)
		{
			continue;
		}
		const ivec2 neighbor_pos = screen_pos + offsets[count];
		if(!is_in_texture(neighbor_pos))
		{
			continue;
		}
		if(entity_id != texelFetch(entity_texture, neighbor_pos, 0)[0])
		{
			return true;
		}
	}
	return false;
}

float strength_normal(const in ivec2 screen_pos)
{
	const vec3 center_normal = texelFetch(normal_texture, screen_pos, 0).xyz;
	if(!is_valid_normal(center_normal))
	{
		return 0.0;
	}
	float strength = 0.0;
	for(int count = 0; count < offsets.length(); ++count)
	{
		if(!is_in_texture(screen_pos + offsets[count]))
		{
			continue;
		}
		const vec3 _normal = texelFetch(normal_texture, screen_pos + offsets[count], 0).xyz;
		if(!is_valid_normal(_normal))
		{
			continue;
		}
		strength += (1.0 - dot(center_normal, _normal)) * weights[count];
	}
	return strength;
}

bool is_valid_normal(const in vec3 normal)
{
	return dot(normal, normal) > 0.0001;
}
// calc slope of texel (-1.0 ~ +1.0)
float slope_depth(const in ivec2 screen_pos)
{
	float slope = 0.0;
	for(int count = 0; count < offsets.length(); ++ count)
	{
		const ivec2 rel_pos = screen_pos + offsets[count];
		if(!is_in_texture(rel_pos))
		{
			continue;
		}
		slope += texelFetch(depth_texture, rel_pos, 0)[0] * weights[count];
	}
	return slope;
}

bool is_in_texture(const in ivec2 pos)
{
	if(
		pos.x < 0
		|| pos.x >= imageSize(edge_image).x
		|| pos.y < 0
		|| pos.y >= imageSize(edge_image).y
	){
		return false;
	}
	return true;
}
