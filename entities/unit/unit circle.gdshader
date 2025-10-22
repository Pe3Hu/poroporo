shader_type canvas_item;

uniform vec2 center = vec2(0.5, 0.5); // Circle center (0.0 to 1.0)
uniform float radius = 0.49;          // Circle radius
uniform float hardness = 0.02;       // Controls the smoothness of the edge

void fragment() {
  vec2 uv = UV - center;
  float dist = length(uv);
  float alpha = smoothstep(radius + hardness, radius - hardness, dist);

  COLOR = vec4(COLOR.rgb, alpha);
}