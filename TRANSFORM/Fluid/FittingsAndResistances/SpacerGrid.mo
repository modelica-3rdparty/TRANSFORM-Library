within TRANSFORM.Fluid.FittingsAndResistances;
model SpacerGrid
  "Rod-bundle spacer grid pressure loss (Rehme modified drag-coefficient method)"
  extends TRANSFORM.Fluid.FittingsAndResistances.BaseClasses.PartialResistancenew;
  input SItf.NonDim epsilon=0.3
    "Blockage ratio = spacer projected frontal area / bundle flow area"
    annotation (Dialog(group="Inputs"));
  input SI.Area crossArea=1e-3 "Bundle flow (free) area"
    annotation (Dialog(group="Inputs"));
  input SI.Length dimension=0.012 "Bundle hydraulic diameter (for Reynolds number)"
    annotation (Dialog(group="Inputs"));
  SI.ReynoldsNumber Re "Bundle Reynolds number";
  SItf.NonDim K "Spacer grid loss coefficient (ref. bundle velocity)";
  SI.Velocity v "Bundle (undisturbed) velocity";
protected
  SItf.NonDim K_signed "Signed loss coefficient";
equation
  Re = abs(m_flow)*dimension/(crossArea*Medium.dynamicViscosity(state));
  K = ClosureRelations.PressureLoss.Functions.SpacerGrids.K_spacerGrid_Rehme(epsilon, Re);
  K_signed = noEvent(if m_flow >= 0 then K else -K);
  dp = K_signed*m_flow^2/(2*Medium.density(state)*crossArea^2);
  v = abs(m_flow)/(Medium.density(state)*crossArea);
  annotation (
    defaultComponentName="spacer",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-90,40},{90,-40}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Rectangle(
          extent={{-14,40},{14,-40}},
          lineColor={0,0,0},
          fillColor={175,175,175},
          fillPattern=FillPattern.Solid),
        Line(points={{-14,0},{14,0}}, color={255,255,255}),
        Line(points={{0,40},{0,-40}}, color={255,255,255})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Loss of one spacer grid in a rod bundle. Use one component for each grid along the bundle. The friction along the rods is not included.</p>
<h4>Equations</h4>
<p><code>dp = K*m_flow^2/(2*rho*A^2)</code>, with the flow area <code>A</code> of the bundle between the grids, and <code>K = Cv(Re)*epsilon^2</code>. The drag coefficient <code>Cv</code> is the fit of [Schikorr2010] to the chart of [Rehme1973], limited to <code>2/epsilon^2</code>, so that <code>K</code> does not exceed 2. The blockage ratio <code>epsilon</code> is typically 0.15 to 0.5.</p>
<h4>References</h4>
<p>[Rehme1973] Rehme, K. Pressure Drop Correlations for Fuel Element Spacers. <i>Nuclear Technology</i> 17, 1973, 15-23.</p>
<p>[Schikorr2010] Schikorr, M., Bubelis, E., Mansani, L. and Litfin, K. Proposal for pressure drop prediction for a fuel bundle with grid spacers using Rehme pressure drop correlations. <i>Nuclear Engineering and Design</i> 240, 2010, 1830-1842.</p>
</html>"));
end SpacerGrid;
