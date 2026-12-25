within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger;
model PrintedCircuitHX "Printed circuit heat exchanger | One unit of channels"
  // wall thickness is based of squishing the channels to rectangles and then
  // taking the average of the remaining heights
  input SI.Length length=1.0 "Channel length"
    annotation (Dialog(group="Inputs"));
  input SI.Length th_tube=0.01 "Thickness of the plate with the tube channels"
    annotation (Dialog(group="Inputs"));
  input SI.Length th_shell=th_tube "Thickness of the plate with the shell channels"
    annotation (Dialog(group="Inputs"));
    input SI.Length r_tube=th_tube/2 "Radius of the half-circle tube channels" annotation (Dialog(group="Inputs"));
    input SI.Length r_shell=th_shell/2 "Radius of the half-circle shell channels" annotation (Dialog(group="Inputs"));
    input SI.Length pitch_tube = 2*r_tube "Center-to-center distance of the tube channels" annotation (Dialog(group="Inputs"));
    input SI.Length pitch_shell = 2*r_shell "Center-to-center distance of the shell channels" annotation (Dialog(group="Inputs"));
  // Each channel uses its whole wall: the metal leads heat around it. The shell side is one flow through all shell
  // channels of the unit, so its areas and perimeter are totals.
  extends StraightPipeHX(
    final nTubes=if plateStructure == "Tube-Shell-Tube" then 2
         elseif plateStructure == "Shell-Tube-Shell" then 1
         else 1,
    surfaceArea_tube={if i == 1 then perimeter_tube*length else 0 for i in 1:nSurfaces_tube},
    surfaceArea_shell={if i == 1 then perimeter_shell*length else 0 for i in 1:nSurfaces_shell},
    final dimension_tube=4*crossArea_tube/perimeter_tube,
    final crossArea_tube=0.5*Modelica.Constants.pi*r_tube^2,
    final perimeter_tube=(2*r_tube+Modelica.Constants.pi*r_tube),
    final length_tube=length,
    final dimension_shell=4*crossArea_shell/perimeter_shell,
    final crossArea_shell=nShells*0.5*Modelica.Constants.pi*r_shell^2,
    final perimeter_shell=nShells*(2*r_shell+Modelica.Constants.pi*r_shell),
    final length_shell=length,
    final th_wall=CF_th_wall*0.5*((th_tube - 0.5*Modelica.Constants.pi*r_tube^2/pitch_tube) + (th_shell - 0.5*Modelica.Constants.pi*r_shell^2/pitch_shell)),
    final drs=fill(th_wall/nR,nR,nV),
    use_flatWall=true,
    widths_wall=fill((pitch_tube + pitch_shell)*(if plateStructure == "Tube-Shell-Tube" then 0.5 else 1), nV));
  parameter String plateStructure="Tube-Shell" "Order of the channels in one unit" annotation (choices(
      choice="Tube-Shell-Tube",
      choice="Tube-Shell",
      choice="Shell-Tube-Shell"));
  parameter SItf.NonDim CF_th_wall = 1.0 "Correction factor of the wall thickness";
  final parameter Real nShells=if plateStructure == "Tube-Shell-Tube" then
      nTubes - 1 elseif plateStructure == "Shell-Tube-Shell" then nTubes + 1
       else nTubes "# of shell channels in one unit";
equation
  assert(pitch_tube >= 2*r_tube,"PrintedCircuitHX: pitch_tube is < 2*r_tube");
  assert(pitch_shell >= 2*r_shell,"PrintedCircuitHX: pitch_shell is < 2*r_shell");
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>One unit, as in <code>CompactPlateHX</code>, with channels that are half circles in the faces of the plates. Every channel transfers heat through its whole wall, flat and curved. This holds while the metal conducts well against the heat transfer of the fluids; with high heat transfer coefficients, or channels that nearly touch, the outer channels of a unit of three transfer less. The wall between the two sides is flat, with the pitch as width and the average plate thickness that the channels leave, times <code>CF_th_wall</code>. Heat passes through one wall between neighboring channels. A pair of Tube-Shell stands for a pair in a stack, with a wall on both sides of each channel.</p><p><img src=\"modelica://TRANSFORM/Resources/Images/Information/Geometry_PrintedCircuitHX.jpg\"/></p>
</html>"));
end PrintedCircuitHX;
