within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.NondimensionalCurves;
model LOFT "LOFT | LOFT system description"
  //https://www.nrc.gov/docs/ML0702/ML070250396.pdf Fig 97 pg 161
  //https://www.nrc.gov/docs/ML0717/ML071720510.pdf figures 2-56 and 2-59
  extends PartialNonDimCurve(table_h=[0.000000, 0.2400; 0.371856, 0.2864;
  0.380506, 0.2328; 0.554996, 0.3467; 0.732815, 0.4586; 0.785398, 0.5000;
  0.811034, 0.4888; 0.908370, 0.5160; 1.107149, 0.6640; 1.570796, 0.9300;
  1.739186, 1.0691; 1.993650, 1.0977; 2.147172, 1.1248; 2.181522, 1.1409;
  2.263564, 1.1842; 2.356194, 1.2200; 2.466852, 1.2378; 2.761086, 1.3793;
  2.944197, 1.4135; 3.141593, 1.4000; 3.522099, 1.1207; 3.926991, 0.5000;
  4.037648, 0.2439; 4.101663, 0.1208; 4.171969, 0.0000; 4.331883,-0.2414;
  4.514993,-0.4904; 4.712389,-0.6800; 5.003846,-0.7615; 5.092895,-0.7586;
  5.497787,-0.5000; 5.608444,-0.3659; 5.742766,-0.2206; 5.868678,-0.0838;
  6.057117, 0.0950; 6.233227, 0.2294; 6.283185, 0.2400],
  table_beta=[0.000000,-0.4700; 0.380506,-0.2328; 0.463648, 0.0000;
  0.785398, 0.1700; 1.107149, 0.6640; 1.570796, 1.2600; 1.670465, 1.3366;
  2.356194, 1.0000; 2.466852, 0.8537; 2.530867, 0.8054; 2.601173, 0.7574;
  2.761086, 0.6897; 2.944197, 0.6346; 3.041924, 0.6040; 3.141593, 0.6000;
  3.241261, 0.6040; 3.338988, 0.6058; 3.682012, 0.6103; 3.926991, 0.5000;
  4.248741, 0.1200; 4.331883,-0.2328; 4.712389,-0.6800; 4.812058,-0.8020;
  4.909785,-0.8365; 5.003846,-0.8257; 5.497787,-0.5000; 5.991729,-0.8257;
  6.183517,-0.5149; 6.283185,-0.4700]);
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Head and torque of a primary coolant pump of LOFT in the TRACE manual [NRC2007, Figs. 2-56 and 2-59], which takes them from the description of the facility [Reeder1978, Fig. 97]. The rated point there, 3530 rpm, 315 l/s and 96 m, is a specific speed of 65 in rpm, m<sup>3</sup>/s and m.</p>
<h4>References</h4>
<p>[NRC2007] U.S. Nuclear Regulatory Commission. <i>TRACE V5.0 User's Manual, Volume 2: Modeling Guidelines</i>. ML071720510, 2007. https://www.nrc.gov/docs/ML0717/ML071720510.pdf</p>
<p>[Reeder1978] Reeder, D. L. <i>LOFT System and Test Description (5.5-ft Nuclear Core 1 LOCEs)</i>. NUREG/CR-0247, TREE-1208, 1978. https://www.nrc.gov/docs/ML0702/ML070250396.pdf</p>
</html>"));
end LOFT;
