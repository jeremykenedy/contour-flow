#ifdef GL_OES_standard_derivatives
#extension GL_OES_standard_derivatives : enable
#endif
precision highp float;
uniform float uLevels, uWeight;
uniform vec2 uPixel;
varying highp vec4 vField;
varying highp vec2 vUV;
varying mediump vec3 vBody, vEdge, vReflection;

void main() {
    vec2 uv=vUV;
    float value=vField.x+.5*(dot(vField.yz,uv)-vField.w);
    // Narrow lit crests and a shadowed lip give each stratum a beveled edge.
    float level=value*uLevels;
#ifdef GL_OES_standard_derivatives
    float pixel=length(vec2(dFdx(level),dFdy(level)));
#else
    float pixel=length(vField.yz*uPixel)*uLevels*2.;
#endif
    float band=fract(level+.5)-.5;
    float width=min(.18,pixel*(.33+.35*uWeight));
    float aa=max(pixel*.72,.0002);
    float edge=1.-smoothstep(width,width+aa,abs(band));
    float shade=smoothstep(-.32,.0,band)*(1.-smoothstep(-.03,.07,band));
    float seam=1.-smoothstep(.0,.14+aa,abs(band));
    float visible=smoothstep(.0002,.004,pixel)*(1.-smoothstep(.16,.55,pixel));

    mediump vec3 color=vBody*(.90-.47*shade*visible)+vReflection;
    color+=vEdge*visible*(edge+.20*seam);
    gl_FragColor=vec4(color,1.);
}
