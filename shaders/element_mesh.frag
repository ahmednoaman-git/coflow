// Living mesh gradient behind the Preferences screen (ElementMeshBackground).
//
// Five soft colour clouds (Sky, Sea, Earth, Energy and the brand's own) are
// blended as a weighted mesh over a base colour, through a slow domain warp so
// they flow into each other instead of sliding. Up to three ripples, one per
// recent pick, bend the field outward as a ring passes and tint it on the way.
//
// Everything is in logical pixels; the Dart side places the clouds and works
// out each ripple's radius and strength, so this only shades.
#version 460 core

#include <flutter/runtime_effect.glsl>

precision highp float;

// xy = canvas size, z = seconds (drives the warp), w = unused.
uniform vec4 uFrame;
// rgb = colour under the clouds.
uniform vec4 uBase;
// Per cloud: centre (xy), radius (z), peak weight (w); then its colour (rgb).
uniform vec4 uCloud0;
uniform vec4 uCloud1;
uniform vec4 uCloud2;
uniform vec4 uCloud3;
uniform vec4 uCloud4;
uniform vec4 uTint0;
uniform vec4 uTint1;
uniform vec4 uTint2;
uniform vec4 uTint3;
uniform vec4 uTint4;
// Per ripple: origin (xy), ring radius (z), ring strength (w, 0 = none);
// then its colour (rgb) and the strength of the glow at its origin (w).
uniform vec4 uRipple0;
uniform vec4 uRipple1;
uniform vec4 uRipple2;
uniform vec4 uRippleTint0;
uniform vec4 uRippleTint1;
uniform vec4 uRippleTint2;

out vec4 fragColor;

// How strongly a ripple's ring sits on this pixel; also how far it pushes the
// field outward there.
float ring(vec2 frag, vec4 ripple, inout vec2 push) {
  if (ripple.w <= 0.0) return 0.0;
  vec2 d = frag - ripple.xy;
  float dist = length(d);
  float width = 28.0 + ripple.z * 0.14;
  float x = (dist - ripple.z) / width;
  float amount = exp(-x * x) * ripple.w;
  if (dist > 0.001) push += d / dist * amount * 18.0;
  return amount;
}

float bloom(vec2 frag, vec4 ripple, vec4 tint) {
  if (tint.w <= 0.0) return 0.0;
  vec2 d = frag - ripple.xy;
  float radius = 70.0 + ripple.z * 0.45;
  return exp(-dot(d, d) / (radius * radius)) * tint.w;
}

float cloud(vec2 p, vec4 c) {
  vec2 d = p - c.xy;
  return c.w * exp(-dot(d, d) / (c.z * c.z));
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  float h = uFrame.y;
  float t = uFrame.z;

  vec2 push = vec2(0.0);
  float r0 = ring(frag, uRipple0, push);
  float r1 = ring(frag, uRipple1, push);
  float r2 = ring(frag, uRipple2, push);

  // Sample from further in, so the field looks pushed out under the ring.
  vec2 p = (frag - push) / h;
  p += 0.050 * vec2(sin(p.y * 3.1 + t * 0.42), sin(p.x * 2.6 - t * 0.37));
  p += 0.024 * vec2(sin(p.y * 6.3 - t * 0.61 + 1.7), sin(p.x * 5.4 + t * 0.53 + 0.4));
  p *= h;

  float w0 = cloud(p, uCloud0);
  float w1 = cloud(p, uCloud1);
  float w2 = cloud(p, uCloud2);
  float w3 = cloud(p, uCloud3);
  float w4 = cloud(p, uCloud4);
  const float baseWeight = 0.22;

  vec3 color = (uBase.rgb * baseWeight
      + uTint0.rgb * w0 + uTint1.rgb * w1 + uTint2.rgb * w2
      + uTint3.rgb * w3 + uTint4.rgb * w4)
      / (baseWeight + w0 + w1 + w2 + w3 + w4);

  color = mix(color, uRippleTint0.rgb, clamp(r0 * 0.45 + bloom(frag, uRipple0, uRippleTint0) * 0.4, 0.0, 0.85));
  color = mix(color, uRippleTint1.rgb, clamp(r1 * 0.45 + bloom(frag, uRipple1, uRippleTint1) * 0.4, 0.0, 0.85));
  color = mix(color, uRippleTint2.rgb, clamp(r2 * 0.45 + bloom(frag, uRipple2, uRippleTint2) * 0.4, 0.0, 0.85));
  color += (r0 + r1 + r2) * 0.035;

  // A little grain, so the long soft gradients don't band.
  float grain = fract(sin(dot(frag, vec2(12.9898, 78.233))) * 43758.5453);
  color += (grain - 0.5) * (2.5 / 255.0);

  fragColor = vec4(clamp(color, 0.0, 1.0), 1.0);
}
