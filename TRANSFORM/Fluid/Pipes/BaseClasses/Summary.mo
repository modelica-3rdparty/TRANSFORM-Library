within TRANSFORM.Fluid.Pipes.BaseClasses;
record Summary "Summary of a pipe's temperatures and positions"
  extends Icons.Record;
  SI.Temperature T_effective "Mass-averaged fluid temperature"
    annotation (Dialog(group="Inputs"));
  SI.Temperature T_max "Maximum fluid temperature" annotation (Dialog(group="Inputs"));
  Real xpos[:] "Distance of each volume center from port_a" annotation (Dialog(group="Inputs"));
  Real xpos_norm[size(xpos,1)] "xpos divided by the pipe length" annotation (Dialog(group="Inputs"));
  annotation (
    defaultComponentName="summary",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Quantities of a pipe collected for plots: mean temperature of the fluid by mass, highest temperature and the positions of the volumes. The pipe model fills it as <code>summary</code>; it adds nothing to the equations.</p>
</html>"));
end Summary;
