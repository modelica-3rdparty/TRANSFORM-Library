within TRANSFORM.Fluid.FittingsAndResistances;
model ElevationChange "Elevation pressure change (i.e., port_a.p - port_b.p = dp = dheight*d*g_n)"
  extends BaseClasses.PartialResistance;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  input SI.Length dheight=0 "Height change (port_b - port_a)"
    annotation (Dialog(group="Inputs"));
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration, from systemTF unless set here"
    annotation (Dialog(group="Inputs"));
  input SI.Density d = Medium.density(state) "Density" annotation (Dialog(group="Inputs"));
equation
  dp = dheight*d*g_n;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false), graphics={
                                                                    Text(
          extent={{-30,-50},{30,-70}},
          textColor={0,0,0},
          textString="dheight")}),                               Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Static pressure change between two heights, for a connection without a pipe. It has no resistance, so another component must determine the flow. Which density is used at reversed flow is on <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistance\">BaseClasses.PartialResistance</a>.</p>
</html>"));
end ElevationChange;
