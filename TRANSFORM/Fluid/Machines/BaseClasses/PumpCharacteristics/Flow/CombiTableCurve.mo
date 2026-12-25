within TRANSFORM.Fluid.Machines.BaseClasses.PumpCharacteristics.Flow;
model CombiTableCurve "Table | V_flow from head | User specified table"
  extends PartialFlowChar(final checkValve=false);

   parameter Real flowChar[:,:]=fill(
       0.0,
       0,
       2) "Head [m] in column 1, volume flow rate [m3/s] in column 2";

  Modelica.Blocks.Tables.CombiTable1Dv FlowChar(table=flowChar,
      smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative) "Flow over head at nominal speed"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

equation

  V_flow/FlowChar.y[1] = affinityLaw_flow;
  head/FlowChar.u[1] = affinityLaw_head;

  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Volume flow rate from a table of head and flow at nominal speed, scaled by the affinity laws, for <code>Pump_Controlled</code> and <code>Pump_Mechanical</code>.</p>
<h4>Use</h4>
<ul>
<li>Give the points in <code>flowChar</code>, the head increasing from row to row. The table is empty by default, and the pump does not run without it.</li>
<li>Outside the table the curve continues as a straight line, so a head above the shut-off head gives reverse flow. There is no check valve.</li>
<li><code>PerformanceCurve_table</code> takes the same table. It uses a monotone cubic spline, where this model uses the Akima interpolation of <code>Modelica.Blocks.Tables.CombiTable1Dv</code>, and it has the option <code>checkValve</code> and a default curve through the nominal point. The two agree at the points of the table.</li>
</ul>
</html>"));
end CombiTableCurve;
