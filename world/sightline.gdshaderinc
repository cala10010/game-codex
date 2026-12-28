// The braces and their lens flares retreat at exactly the same height.
// Surveying from above the dock bypasses the near arch entirely.
float canopy_limit(vec3 eye,float back_z){
 if(eye.y>30.)return 1.54;
 float deck=eye.z-30.*back_z;
 return max(1.54, 8.8+1.87*(deck+3.95));
}
