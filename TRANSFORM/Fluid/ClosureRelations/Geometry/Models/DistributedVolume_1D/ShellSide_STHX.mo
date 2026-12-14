within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D;
model ShellSide_STHX
  "Shell-and-tube heat exchanger | Shell side"
  parameter Real nTubes(min=0)=1 "# of parallel tubes";
  input SI.Length length_shell = 1.0 "Overall shell side length"
    annotation (Dialog(group="Inputs"));
  input SI.Diameter D_o_shell=4*crossAreaEmpty_shell/perimeterEmpty_shell "Outer diameter of the empty shell-side flow area"
    annotation (Dialog(group="Inputs"));
  input SI.Diameter D_i_shell=0  "Inner diameter of the empty shell-side flow area, if an annulus"
    annotation (Dialog(group="Inputs"));
  input SI.Area crossAreaEmpty_shell = 0.25*pi*(D_o_shell^2-D_i_shell^2) "Cross-sectional area of an empty shell (i.e., no tubes)"
    annotation (Dialog(group="Inputs"));
  input SI.Length perimeterEmpty_shell = pi*(D_o_shell+D_i_shell) "Wetted perimeter of an empty shell (i.e., no tubes)"
    annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea_shell = pi*D_o_tube*length_tube*nTubes "Heat transfer surface area"
    annotation (Dialog(group="Inputs"));
  extends StraightPipe(
      final length = length_shell,
      final dimension = 4*crossAreaEmpty_shell/perimeterEmpty_shell,
      final crossArea = crossArea_shell,
      final perimeter = perimeter_shell,
      final surfaceArea = {if i == 1 then surfaceArea_shell + 0 else 0 for i in 1:nSurfaces});
  input SI.Length length_tube "Overall tube side length"
    annotation (Dialog(group="Inputs: Tube"));
  input SI.Length D_o_tube   "Outer diameter of tubes"
    annotation (Dialog(group="Inputs: Tube"));
  SItf.NonDim lengthRatio = length_tube/length_shell "Ratio of tube length to shell length";
  SI.Area crossAreaWithLratio_tube = 0.25*pi*D_o_tube*D_o_tube*nTubes*lengthRatio "Cross section of all (round) tubes, scaled by lengthRatio";
  SI.Length perimeterWithLratio_tube = pi*D_o_tube*nTubes*lengthRatio "Outer perimeter of all (round) tubes, scaled by lengthRatio";
  SI.Area crossArea_shell = crossAreaEmpty_shell-crossAreaWithLratio_tube "Cross-sectional flow area of shell";
  SI.Length perimeter_shell = perimeterEmpty_shell + perimeterWithLratio_tube "Wetted perimeter of shell";
equation
  assert(crossArea_shell > 0, "Cross flow area of tubes is greater than the area of the empty shell");
  annotation (defaultComponentName="geometry",
    Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Shell side of a shell-and-tube heat exchanger whose tubes may be longer than the shell: the cross section and perimeter of the tubes are scaled by <code>length_tube/length_shell</code>, so the shell keeps its length and the right fluid volume. The flow area is that along the tubes, not across them between baffles. Use <code>StraightPipe</code> for the tube side.</p>
</html>"));
end ShellSide_STHX;
