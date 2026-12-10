module dulse_gfx_preset.uniform.post_blur;

import dulse;

struct UniformBlurDirectional
{
	float angle;
	float interval;
	int samples = 2;
	int lines = 1;
}
