shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform float clock=0.;
varying vec3 world;

float hash(vec2 p){
	vec3 z=fract(p.xyx*vec3(.1031,.11369,.13787));
	z+=dot(z,z.yzx+19.19);
	return fract((z.x+z.y)*z.z);
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec3 n=mat3(INV_VIEW_MATRIX)*NORMAL;
	vec3 dir=normalize(world-CAMERA_POSITION_WORLD);
	float dist=length(VERTEX);
	vec2 uv=vec2(dot(world.xz,vec2(n.z,-n.x)),world.y);
	float id=hash(round(COLOR.rb*255.));
	float high=step(.51,id);
	vec2 tile=uv*vec2(.437+.29*high,.313+.124*high);
	vec2 cell=floor(tile);
	vec2 q=fract(tile);
	vec2 aa=min(vec2(.4),fwidth(tile)*.56);
	float h=hash(cell);
	float strip=hash(vec2(cell.y,id));
	float home=hash(vec2(floor(cell.x*.253),cell.y));
	float lit=smoothstep(.663,.924,h*.564+home*.321+strip*.253);
	float mullion=smoothstep(.014,.059+aa.x,min(q.x,1.-q.x));
	float slab=smoothstep(.151,.181+aa.y,q.y)*(1.-smoothstep(.85-aa.y,.939,q.y));
	float window=mullion*slab;
	// At close range the far wall of the office shifts behind the glass.
	float near=1.-smoothstep(57.,149.,dist);
	vec2 inside=fract(tile+.293*vec2(dir.z+dir.x,dir.y));
	float blind=.618+.382*smoothstep(-.659,.34,sin(inside.y*47.)+.773);
	float desk=(1.-smoothstep(.247,.375,inside.y))*step(.183,inside.x);
	float post=1.-smoothstep(.0,.053,abs(inside.x-.147));
	float curtain=smoothstep(.13,.185,inside.x);
	float fit=blind*(.42+.58*curtain)*(1.-.682*desk)*(1.-.63*post);
	window*=mix(1.,fit+.219*smoothstep(.744,.85,q.y),near);
	vec3 light=mix(vec3(.078,.193,.719),vec3(.472,.675,1.129),home);
	if(strip>.77)light=vec3(1.441,.667,.215);
	if(strip<.22)light=vec3(.724,.207,1.174);
	float depth=1.-smoothstep(80.,487.,dist)*.77;
	vec3 c=COLOR.rgb*(.133+.114*id+.152*h);
	c+=light*window*lit*(.418+.716*h)*depth;
	vec3 r=reflect(dir,n);
	float bend=sin(world.z*.271+world.y*.543+clock*.276);
	float bands=sin(r.x*19.+r.z*27.+world.x*.13+bend*.273);
	float street=pow(max(0.,bands),9.)*(.44+.51*h);
	c+=vec3(.032,.066,.186)*street*(.31+.69*window);
	c+=vec3(.014,.013,.036)*pow(1.-abs(dot(dir,n)),3.);
	float clip=step(.954,strip)*step(id,.57);
	c+=mix(vec3(.257,.164,1.559),vec3(.967,.079,1.47),h*.37+id)*clip*smoothstep(.883,.938,q.y);
	c*=.77+.23*smoothstep(-.36,.41,sin(tile.x*1.42));
	float reflection=pow(abs(cos(r.z*12.+r.x*29.+r.y*8.+bend*.09)),24.);
	c+=vec3(.058,.093,.239)*reflection*near*(.25+.75*window);
	float lintel=1.-smoothstep(.012,.053+aa.y,abs(q.y-.127));
	c+=vec3(.027,.043,.077)*lintel*(.5+.5*street);
	float sill=pow(abs(cos(tile.y*PI*.25)),41.);
	c+=vec3(.107,.073,.247)*sill*near*(.28+street);
	c*=1.-.575*abs(n.y);
	float haze=smoothstep(7.,691.,dist);
	c=mix(c,vec3(.047,.075,.153),haze);
	ALBEDO=c;
}
