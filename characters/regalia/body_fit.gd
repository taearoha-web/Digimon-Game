class_name BodyFit
extends RefCounted
## Where the picked hero bodies (ChibiBodies) carry their torso, hips and head, measured on
## the sculpts: their bones sit elsewhere in the flesh than the original chibi's, so armour
## cut for the original is moved (and widened) by this before it is worn.
const FITS := {
	"0_1": {"Chest": [Vector3(0, 0.02, -0.004), Vector3.ONE]},
	"0_2": {"Chest": [Vector3(0, 0.02, 0.118), Vector3.ONE], "Hips": [Vector3(0, 0, -0.042), Vector3.ONE]},
	"0_3": {"Chest": [Vector3(0, 0.02, -0.036), Vector3(1.14, 1.0, 1.25)], "Hips": [Vector3(0, 0, -0.004), Vector3(1.16, 1.0, 1.06)], "Head": [Vector3(0, 0, -0.018), Vector3(1.1, 1.0, 1.06)]},
	"1_1": {"Chest": [Vector3(0, 0.016, 0.002), Vector3(1.1, 1.0, 1.23)], "Hips": [Vector3(0, 0, 0.014), Vector3(1.16, 1.0, 1.15)], "Head": [Vector3(0, 0, 0.034), Vector3.ONE]},
	"1_2": {"Chest": [Vector3(0, 0.012, 0.066), Vector3.ONE], "Hips": [Vector3(0, 0, -0.012), Vector3.ONE], "Head": [Vector3(0, 0, 0.034), Vector3.ONE]},
	"1_3": {"Chest": [Vector3(0, 0.02, 0.086), Vector3(1.04, 1.0, 1.04)], "Hips": [Vector3(0.008, 0, 0.004), Vector3(1.14, 1.0, 1.06)]},
}


## The fit of armour on [param bone] for a look, in the model's axes.
static func of(look: Dictionary, bone: String) -> Transform3D:
	var fit: Array = FITS.get("%d_%d" % [clampi(int(look.get("gender", 0)), 0, 1), ChibiBodies.index(look)], {}).get(bone, [])
	return Transform3D.IDENTITY if fit.is_empty() else Transform3D(Basis.from_scale(fit[1]), fit[0])
