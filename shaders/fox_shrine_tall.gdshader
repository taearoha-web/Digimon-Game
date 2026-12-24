shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// The gates, trees and halls: they open where they would hide the hero.
#define SEE_THROUGH
#include "res://shaders/fox_shrine.gdshaderinc"
