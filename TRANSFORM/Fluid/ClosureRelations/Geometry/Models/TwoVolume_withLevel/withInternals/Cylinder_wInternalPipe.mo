within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals;
model Cylinder_wInternalPipe "Cylinder with internal tubes | Vertical or horizontal"
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.Cylinder(
      V_vapor_start = pi*r_inner^2*length - nTubes*pi*r_tube_outer^2*length_tube - V_liquid_start);
  parameter Real nTubes=1 "Total # of parallel tubes"
     annotation(Dialog(group="Parameters: Internal Structure"));
  parameter SI.Length length_tube=length "Effective length of one tube"
     annotation(Dialog(group="Parameters: Internal Structure"));
  parameter SI.Length r_tube_inner=0.01 "Inner radius of an internal tube"
     annotation(Dialog(group="Parameters: Internal Structure"));
  parameter SI.Length th_tube=0.001 "Wall thickness of an internal tube"
     annotation(Dialog(group="Parameters: Internal Structure"));
  extends PartialWithInternals(
  surfaceAreaInt_WInt=nTubes*2*pi*r_tube_inner*length_tube,
  surfaceAreaInt_WExt=nTubes*2*pi*r_tube_outer*length_tube,
  V_internals=VInt);
  final parameter SI.Length r_tube_outer=r_tube_inner+th_tube "Outer radius of an internal tube";
  SI.Volume VInt "Total volume of the internal tubes, bore included";
equation
  assert(V-VInt > 0, "Internal structure volume is greater than the component volume");
  VInt = nTubes*pi*r_tube_outer^2*length_tube;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Cylinder_wInternalPipe;
