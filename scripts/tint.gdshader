shader_type canvas_item;
// Tints a texture towards `tint` while keeping its shading: each pixel's
// brightness is re-coloured with the tint, then blended in by `amount`.

uniform vec4 tint : source_color = vec4(1.0);
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float brightness = 1.0;  // scales the tinted colour (dark art needs > 1)

// The node's modulate, kept apart: in fragment() COLOR already has the texture
// multiplied in, so using it directly would apply the texture twice.
varying vec4 modulate_colour;

void vertex() {
	modulate_colour = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 tinted = tint.rgb * clamp((lum * 3.2 + 0.35) * brightness, 0.0, 1.4);
	COLOR = vec4(mix(c.rgb, tinted, amount), c.a) * modulate_colour;
}
