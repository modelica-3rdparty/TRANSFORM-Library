within TRANSFORM.Fluid.Valves;
model ValveDiscrete "On-off valve with linear pressure drop"
  extends TRANSFORM.Fluid.Valves.BaseClasses.PartialTwoPortTransport;
  parameter SI.AbsolutePressure dp_nominal
    "Nominal pressure drop at full opening"
    annotation(Dialog(group="Nominal operating point"));
  parameter Medium.MassFlowRate m_flow_nominal
    "Nominal mass flow rate at full opening";
  final parameter Modelica.Fluid.Types.HydraulicConductance k=m_flow_nominal/
      dp_nominal "Hydraulic conductance at full opening";
  Modelica.Blocks.Interfaces.BooleanInput open "= true to open the valve"
  annotation (Placement(transformation(
        origin={0,80},
        extent={{-20,-20},{20,20}},
        rotation=270)));
  parameter Real opening_min(min=0)=0
    "Remaining opening if closed, causing small leakage flow";
equation
  m_flow = if open then 1*k*dp else opening_min*k*dp;
  // Isenthalpic state transformation (no storage and no loss of energy)
  port_a.h_outflow = inStream(port_b.h_outflow);
  port_b.h_outflow = inStream(port_a.h_outflow);
annotation (
  Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}), graphics={
        Line(points={{0,50},{0,0}}),
        Rectangle(
          extent={{-20,60},{20,50}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-100,50},{100,-50},{100,50},{0,0},{-100,-50},{-100,50}},
          fillColor=DynamicSelect({255,255,255}, if open > 0.5 then {0,255,0} else
                    {255,255,255}),
          lineColor={0,0,0},
          fillPattern=FillPattern.Solid)}),
  Documentation(info="<html>
<p>Simple on-off valve: while <code>open</code> is true, the pressure drop is in proportion to the flow; otherwise the flow is zero, or a small leakage if <code>opening_min</code> is above zero. Use it when the pressure drop of the open valve need not be accurate. The medium does not affect the pressure drop, but it must match that of the connected components.</p>
</html>",
    revisions="<html>
<ul>
<li><i>Nov 2005</i>
    by Katja Poschlad (based on ValveLinear).</li>
</ul>
</html>"));
end ValveDiscrete;
