within TRANSFORM.Fluid.FittingsAndResistances;
model Orifice
  "Thin square-edged orifice plate in a pipe (minor loss)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimension=0.05 "Pipe inner diameter"
    annotation (Dialog(group="Inputs"));
  input SI.Length diameter_orifice=0.025 "Orifice bore diameter"
    annotation (Dialog(group="Inputs"));
  SItf.NonDim K "Minor loss coefficient (ref. full-pipe velocity)";
  SI.Velocity v "Velocity in the full pipe";
  Real areaRatio=(diameter_orifice/dimension)^2 "Open-area ratio (bore/pipe)";
  SI.Area crossArea=0.25*Modelica.Constants.pi*dimension^2
    "Full pipe cross-sectional area";
protected
  SItf.NonDim K_signed "Signed minor loss coefficient";
equation
  K = ClosureRelations.PressureLoss.Functions.Orifices.K_thinOrifice(areaRatio);
  K_signed = noEvent(if m_flow >= 0 then K else -K);
  dp = K_signed*m_flow^2/(2*Medium.density(state)*crossArea^2);
  v = abs(m_flow)/(Medium.density(state)*crossArea);
  annotation (
    defaultComponentName="orifice",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-90,30},{90,-30}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Rectangle(
          extent={{-6,30},{6,14}},
          lineColor={0,0,0},
          fillColor={175,175,175},
          fillPattern=FillPattern.Solid),
        Rectangle(
          extent={{-6,-14},{6,-30}},
          lineColor={0,0,0},
          fillColor={175,175,175},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Permanent pressure loss of a thin square-edged orifice plate in a round pipe, the same in both flow directions. The thickness of the plate does not enter.</p>
<h4>Equations</h4>
<p><code>dp = K*m_flow^2/(2*rho*A^2)</code>, with the flow area <code>A</code> of the full pipe and <code>K = (1 + 0.707*sqrt(1 - a) - a)^2/a^2</code> for the area ratio <code>a = (diameter_orifice/dimension)^2</code>. The square root is that of the translation of 1966; the third edition (1994, diagram 4-14) has the exponent 0.375 in its place, which gives a somewhat larger loss.</p>
<h4>References</h4>
<p>Idelchik, I. E. <i>Handbook of Hydraulic Resistance: Coefficients of Local Resistance and of Friction</i>. AEC-tr-6630, U.S. Atomic Energy Commission, 1966, p. 139.</p>
</html>"));
end Orifice;
