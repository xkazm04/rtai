// The crossing has straight lanes. Both approaches blend to the expressway
// in the neighbouring districts. Keep in step with MailCourse.center.
float motorway(float z) {
	float angle = z * TAU / 920.;
	return -8. + 13. * sin(2. * angle + .8) - 5. * sin(4. * angle);
}
float straighten(float z) {
	float edge = min(abs(1117. + z), abs(7257. + z));
	return 1. - smoothstep(450., 604., edge);
}
