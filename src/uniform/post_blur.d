module dulse_gfx_preset.uniform.post_blur;

import dulse_core;
import std.math:abs;

struct UniformBlurDirectional
{
	float angle = 0.0;
	float interval = 5.0;
	int samples = 2;
	int lines = 1;

	invariant
	{
		assert(abs(angle) <= 360.0, "interval should be in [-360° .. +360°]");
		assert(abs(interval) <= 100.0 , "interval should be in [-100 ~ +100]");
		assert(samples <= 8, "sampling point per line is too many");
		assert(lines <= 8, "sampling lines is too many");
	}
}
