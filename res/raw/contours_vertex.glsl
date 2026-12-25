precision highp float;
attribute vec2 aPosition;
uniform float uPhase, uRelief;
uniform vec2 uPixel;
varying highp vec4 vField;
varying highp vec2 vUV;
uniform vec3 uLow, uHigh, uInk;
uniform float uLight;
varying mediump vec3 vBody, vEdge, vReflection;

vec3 hill(vec2 p,float falloff) {
    float value=exp(-dot(p,p)*falloff);
    return vec3(value,-2.0*falloff*p*value);
}

void main() {
    // Extend the grid beyond the camera so even low valleys cover the viewport.
    vec2 uv=.5+aPosition*vec2(.86,1.4);
    vUV=uv;
    float t=uPhase;
    vec2 size=vec2(4.1,4.1*uPixel.x/uPixel.y);
    vec2 p=(uv-.5)*size;
    p+=vec2(.32*sin(t),.24*cos(t));
    float wx=.23*sin(p.y*1.6+t);
    float wy=.18*sin(p.x*1.3-t);
    vec2 q=p+vec2(wx,wy);
    vec3 north=hill(q+vec2(1.05+.16*sin(t),.18),2.1);
    vec3 center=hill(q-vec2(.22,.34+.18*cos(t)),2.8);
    vec3 east=hill(q-vec2(1.25,-.62),2.3);
    vec3 south=hill(q-vec2(-.88,.78),2.5);
    vec3 bowl=hill(q-vec2(.23,-.24),2.0);
    float a=q.x*2.4+.35*cos(q.y*1.9)+t;
    float b=q.y*2.6-t;
    float wave=sin(a)*cos(b);
    vec2 waveGradient=vec2(2.4*cos(a)*cos(b),
        -.665*sin(q.y*1.9)*cos(a)*cos(b)-2.6*sin(a)*sin(b));
    vec3 h;
    if(uRelief<.5) {
        h=vec3(.39,0.,0.)+.27*north+.24*center+.24*east+.20*south-.10*bowl;
    } else if(uRelief<1.5) {
        h=vec3(.62,0.,0.)-.25*north-.22*center+.15*east-.19*bowl;
    } else {
        h=vec3(.51-q.y*.15,0.,-.15)+.22*north-.13*center+.18*south;
    }
    h+=vec3(wave,waveGradient)*.065;
    vec2 gradient=vec2(h.y+h.z*.234*cos(p.x*1.3-t),
        h.z+h.y*.368*cos(p.y*1.6+t));
    vec2 gradientUV=gradient*size;
    vField=vec4(h.x,gradientUV,dot(gradientUV,uv));
    vec2 world=(uv-.5)*size;
    float elevation=clamp(h.x-.46,-.46,.46);
    float z=world.y-.82*elevation;
    float w=1.+.104*z;
    float drift=.13*sin(t)+.09*cos(2.*t);
    gl_Position=vec4(.50*world.x+drift,.74*world.y+1.35*elevation,.18*z,w);
    vec3 sun=normalize(vec3(-.86+.39*sin(t),.55+.48*cos(t),.56+.18*sin(2.*t)));

    // Shade the terrain once per vertex. Only the fine contour edges need pixel precision.
    vec3 normal=normalize(vec3(-gradient*3.4,1.));
    vec3 eye=normalize(vec3(-.17*world.x,-1.-.13*world.y,.64));
    float facing=max(0.,dot(eye,normal));
    float diffuse=clamp(dot(normal,sun)*.67+.33,0.,1.);
    float glint=max(0.,dot(normal,normalize(sun+eye)));
    float rim=1.-facing;
    rim*=rim;

    vec3 base=mix(uLow,uHigh,smoothstep(.20,.79,h.x));
    vec3 metal=mix(uInk,vec3(1.,.68,.31),smoothstep(.48,.65,h.x));
    vec3 spec=metal*(.16*rim+.38*pow(glint,12.))+vec3(1.,.88,.69)*.63*pow(glint,70.);
    float haze=smoothstep(.0,2.5,world.y)*.42;
    vec2 screen=gl_Position.xy*(.5/w);
    float light=uLight*max(0.,1.-.73*dot(screen,screen));
    vBody=base*(.16+diffuse*.94)*light*(1.-haze);
    vEdge=metal*(.18+.51*diffuse+.22*rim)*light*(1.-haze);
    vReflection=mix(spec,uLow+.2*uHigh,haze)*light;
}
