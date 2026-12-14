within TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume;
model Annulus "Annulus | From its inner and outer areas"
  input SI.Length length = 1.0 "Annulus length" annotation (Dialog(group="Inputs"));
  input SI.Area crossArea_inner = 0.0 "Cross-sectional area within the inner wall" annotation (Dialog(group="Inputs"));
  input SI.Area crossArea_outer = 0.0 "Cross-sectional area within the outer wall" annotation (Dialog(group="Inputs"));
  SI.Area crossArea = crossArea_outer - crossArea_inner "Cross-sectional area between the walls";
  extends TRANSFORM.Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume(
     final V=pi*crossArea*length, dheight=length*sin(angle));
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)));
end Annulus;
