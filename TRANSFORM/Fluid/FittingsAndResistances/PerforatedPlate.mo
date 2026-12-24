within TRANSFORM.Fluid.FittingsAndResistances;
model PerforatedPlate
  "Perforated plate / multi-hole orifice in a pipe (minor loss)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SI.Length dimension=0.05 "Pipe (face) inner diameter"
    annotation (Dialog(group="Inputs"));
  parameter Boolean use_porosity=true
    "= true to use porosity, false nHoles and diameter_hole"
    annotation (Evaluate=true);
  input SItf.NonDim porosity=0.3 "Open-area ratio = total hole area / face area"
    annotation (Dialog(group="Inputs", enable=use_porosity));
  parameter Integer nHoles=50 "# of holes"
    annotation (Dialog(enable=not use_porosity));
  input SI.Length diameter_hole=0.005 "Diameter of a single hole"
    annotation (Dialog(group="Inputs", enable=not use_porosity));
  SItf.NonDim K "Minor loss coefficient (ref. full-pipe velocity)";
  SI.Velocity v "Velocity in the full pipe";
  SI.Area crossArea=0.25*Modelica.Constants.pi*dimension^2 "Face cross-sectional area";
  Real areaRatio=if use_porosity then porosity else nHoles*(diameter_hole/
      dimension)^2 "Open-area ratio";
protected
  SItf.NonDim K_signed "Signed minor loss coefficient";
equation
  K = ClosureRelations.PressureLoss.Functions.Orifices.K_thinOrifice(areaRatio);
  K_signed = noEvent(if m_flow >= 0 then K else -K);
  dp = K_signed*m_flow^2/(2*Medium.density(state)*crossArea^2);
  v = abs(m_flow)/(Medium.density(state)*crossArea);
  annotation (
    defaultComponentName="plate",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-90,40},{90,-40}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Rectangle(
          extent={{-5,40},{5,-40}},
          lineColor={0,0,0},
          fillColor={175,175,175},
          fillPattern=FillPattern.Solid),
        Line(points={{-5,24},{5,24}}, color={255,255,255}),
        Line(points={{-5,8},{5,8}}, color={255,255,255}),
        Line(points={{-5,-8},{5,-8}}, color={255,255,255}),
        Line(points={{-5,-24},{5,-24}}, color={255,255,255})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss of a thin plate with many holes in a round pipe, such as a flow distributor: the correlation of <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.Orifice\">Orifice</a>, with the total open area of the holes over the area of the pipe. The loss coefficient refers to the velocity in the full pipe, and the thickness of the plate does not enter.</p>
<h4>References</h4>
<p>Idelchik, I. E. <i>Handbook of Hydraulic Resistance: Coefficients of Local Resistance and of Friction</i>. AEC-tr-6630, U.S. Atomic Energy Commission, 1966, p. 139.</p>
</html>"));
end PerforatedPlate;
