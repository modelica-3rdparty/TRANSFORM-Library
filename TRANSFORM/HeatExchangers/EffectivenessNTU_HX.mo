within TRANSFORM.HeatExchangers;
model EffectivenessNTU_HX "Steady effectiveness-NTU heat exchanger model that calculates the heat flow"
  extends TRANSFORM.Fluid.Interfaces.Records.Visualization_showName;
  replaceable package Medium_1 = Modelica.Media.Interfaces.PartialMedium "Side 1 medium"
    annotation (choicesAllMatching=true);
  replaceable package Medium_2 = Modelica.Media.Interfaces.PartialMedium "Side 2 medium"
    annotation (choicesAllMatching=true);

  replaceable model EffectivenessNTU =
      TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations.ConcentricTube (counterflow=true)
    constrainedby TRANSFORM.HeatExchangers.ClosureRelations.Models.EffectivenessNTU_Relations.PartialEffectivenessNTU
    "Flow arrangement; ConcentricTube is counter flow only with counterflow = true"
    annotation (choicesAllMatching=true);

  input SI.CoefficientOfHeatTransfer U=1000 "Overall heat transfer coefficient, for surfaceArea"
    annotation (Dialog(group="Inputs"));
  input SI.Area surfaceArea=1 "Heat transfer area"
    annotation (Dialog(group="Inputs"));
  input SI.ThermalConductance UA=U*surfaceArea "Overall heat transfer conductance; if given, U and surfaceArea have no effect"
    annotation (Dialog(group="Inputs"));
  input SItf.HydraulicResistance R_1=1 "Side 1 hydraulic resistance"
    annotation (Dialog(group="Inputs"));
  input SItf.HydraulicResistance R_2=1 "Side 2 hydraulic resistance"
    annotation (Dialog(group="Inputs"));
  input SI.SpecificHeatCapacity cp_1=Medium_1.specificHeatCapacityCp(state_1) "Side 1 specific heat capacity"
    annotation (Dialog(group="Inputs"));
  input SI.SpecificHeatCapacity cp_2=Medium_2.specificHeatCapacityCp(state_2) "Side 2 specific heat capacity"
    annotation (Dialog(group="Inputs"));

  parameter SI.AbsolutePressure p_start_1=Medium_1.p_default "Pressure"
    annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_start_2=Medium_2.p_default "Pressure"
    annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.Temperature T_start_1=Medium_1.T_default "Temperature"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature T_start_2=Medium_2.T_default "Temperature"
    annotation (Dialog(tab="Initialization", group="Start Value: Temperature"));
  parameter SI.MassFlowRate m_flow_start_1=0 "Mass flow rate"
    annotation (Dialog(tab="Initialization"));
  parameter SI.MassFlowRate m_flow_start_2=0 "Mass flow rate"
    annotation (Dialog(tab="Initialization"));

  SI.HeatFlowRate Q_flow "Heat flow rate from side 1 to side 2";
  SI.MassFlowRate m_flow_1 "Side 1 mass flow rate from port_a1 to port_b1";
  SI.MassFlowRate m_flow_2 "Side 2 mass flow rate from port_a2 to port_b2";
  SI.Temperature T_in_1 "Side 1 temperature of the arriving fluid";
  SI.Temperature T_in_2 "Side 2 temperature of the arriving fluid";
  SI.Temperature T_out_1 "Side 1 temperature of the leaving fluid";
  SI.Temperature T_out_2 "Side 2 temperature of the leaving fluid";
  SI.ThermalConductance C_1 "Side 1 heat capacity rate";
  SI.ThermalConductance C_2 "Side 2 heat capacity rate";
  SI.ThermalConductance C_min "Smaller of the two heat capacity rates";
  SI.ThermalConductance C_max "Larger of the two heat capacity rates";
  SItf.NonDim NTU "Number of transfer units";
  SItf.NonDim epsilon "Effectiveness";

  // No start pressures at the ports: they are those of the volumes beside them and would replace their start values
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a1(
    redeclare package Medium = Medium_1,
    m_flow(start=m_flow_start_1),
    h_outflow(start=Medium_1.specificEnthalpy_pTX(
          p_start_1,
          T_start_1,
          Medium_1.X_default))) "Side 1 port a (inlet)" annotation (Placement(transformation(
          extent={{-110,30},{-90,50}}), iconTransformation(extent={{-110,30},{-90,
            50}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b1(
    redeclare package Medium = Medium_1,
    m_flow(start=-m_flow_start_1),
    h_outflow(start=Medium_1.specificEnthalpy_pTX(
          p_start_1,
          T_start_1,
          Medium_1.X_default))) "Side 1 port b (outlet)" annotation (Placement(
        transformation(extent={{90,30},{110,50}}), iconTransformation(extent={{90,
            30},{110,50}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a2(
    redeclare package Medium = Medium_2,
    m_flow(start=m_flow_start_2),
    h_outflow(start=Medium_2.specificEnthalpy_pTX(
          p_start_2,
          T_start_2,
          Medium_2.X_default))) "Side 2 port a (inlet)" annotation (Placement(transformation(extent={{90,
            -50},{110,-30}}), iconTransformation(extent={{90,-50},{110,-30}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b2(
    redeclare package Medium = Medium_2,
    m_flow(start=-m_flow_start_2),
    h_outflow(start=Medium_2.specificEnthalpy_pTX(
          p_start_2,
          T_start_2,
          Medium_2.X_default))) "Side 2 port b (outlet)" annotation (Placement(
        transformation(extent={{-110,-50},{-90,-30}}), iconTransformation(
          extent={{-110,-50},{-90,-30}})));

  EffectivenessNTU effectivenessNTU(
    C_1=C_1,
    C_2=C_2,
    C_min=C_min,
    C_max=C_max,
    C_r=C_min/max(C_max, C_small),
    reversed=not (forward_1 == forward_2),
    final inputNTU=true,
    u=NTU) "Effectiveness-NTU relation"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));

protected
  constant SI.ThermalConductance C_small=Modelica.Constants.eps "Keeps the divisions away from zero when a stream is at rest";
  Boolean forward_1 "= true if side 1 flows from port_a1 to port_b1";
  Boolean forward_2 "= true if side 2 flows from port_a2 to port_b2";
  SI.AbsolutePressure p_in_1 "Side 1 pressure at the inlet";
  SI.AbsolutePressure p_in_2 "Side 2 pressure at the inlet";
  SI.SpecificEnthalpy h_in_1 "Side 1 specific enthalpy of the arriving fluid";
  SI.SpecificEnthalpy h_in_2 "Side 2 specific enthalpy of the arriving fluid";
  SI.MassFraction Xi_in_1[Medium_1.nXi] "Side 1 mass fractions of the arriving fluid";
  SI.MassFraction Xi_in_2[Medium_2.nXi] "Side 2 mass fractions of the arriving fluid";
  Medium_1.ThermodynamicState state_1 "Side 1 state of the arriving fluid";
  Medium_2.ThermodynamicState state_2 "Side 2 state of the arriving fluid";
  SI.Temperature T_iso_1 "Side 1 temperature of the leaving fluid without the pressure loss, to check the heat capacity";
  SI.Temperature T_iso_2 "Side 2 temperature of the leaving fluid without the pressure loss, to check the heat capacity";
  SI.SpecificEnthalpy dh_1 "Side 1 enthalpy given off";
  SI.SpecificEnthalpy dh_2 "Side 2 enthalpy taken up";

equation
  // Arriving fluid
  forward_1 = m_flow_1 >= 0;
  forward_2 = m_flow_2 >= 0;
  p_in_1 = if forward_1 then port_a1.p else port_b1.p;
  p_in_2 = if forward_2 then port_a2.p else port_b2.p;
  h_in_1 = if forward_1 then inStream(port_a1.h_outflow) else inStream(port_b1.h_outflow);
  h_in_2 = if forward_2 then inStream(port_a2.h_outflow) else inStream(port_b2.h_outflow);
  Xi_in_1 = if forward_1 then inStream(port_a1.Xi_outflow) else inStream(port_b1.Xi_outflow);
  Xi_in_2 = if forward_2 then inStream(port_a2.Xi_outflow) else inStream(port_b2.Xi_outflow);
  state_1 = Medium_1.setState_phX(p_in_1, h_in_1, Xi_in_1);
  state_2 = Medium_2.setState_phX(p_in_2, h_in_2, Xi_in_2);
  T_in_1 = Medium_1.temperature(state_1);
  T_in_2 = Medium_2.temperature(state_2);

  // Heat flow
  C_1 = abs(m_flow_1)*cp_1;
  C_2 = abs(m_flow_2)*cp_2;
  C_min = min(C_1, C_2);
  C_max = max(C_1, C_2);
  NTU = UA/max(C_min, C_small);
  epsilon = effectivenessNTU.epsilon;
  Q_flow = epsilon*C_min*(T_in_1 - T_in_2);

  // Q_flow/abs(m_flow), written without a division for the stream with the smaller rate, which may be at rest
  dh_1 = noEvent(if C_1 <= C_2 then epsilon*cp_1*(T_in_1 - T_in_2) else epsilon*C_2/abs(m_flow_1)*(T_in_1 - T_in_2));
  dh_2 = noEvent(if C_2 <= C_1 then epsilon*cp_2*(T_in_1 - T_in_2) else epsilon*C_1/abs(m_flow_2)*(T_in_1 - T_in_2));
  T_iso_1 = Medium_1.temperature(Medium_1.setState_phX(p_in_1, h_in_1 - dh_1, Xi_in_1));
  T_out_1 = Medium_1.temperature(Medium_1.setState_phX(if forward_1 then port_b1.p else port_a1.p, h_in_1 - dh_1, Xi_in_1));
  T_iso_2 = Medium_2.temperature(Medium_2.setState_phX(p_in_2, h_in_2 + dh_2, Xi_in_2));
  T_out_2 = Medium_2.temperature(Medium_2.setState_phX(if forward_2 then port_b2.p else port_a2.p, h_in_2 + dh_2, Xi_in_2));

  assert(cp_1 > 0 and cp_2 > 0, "The medium of side 1 or side 2 has no heat capacity at the inlet, as in some two-phase states. If the fluid boils or condenses in the whole exchanger, set its cp_1 or cp_2 to a very large value; otherwise use a discretized exchanger such as GenericDistributed_HX.");
  // The mean heat capacity between inlet and outlet is at most a factor of 2 from the one used; 1 K of margin.
  assert(noEvent(abs(dh_1) <= 2*cp_1*(abs(T_iso_1 - T_in_1) + 1) and abs(dh_1) >= 0.5*cp_1*(abs(T_iso_1 - T_in_1) - 1)), "The heat capacity of side 1 changes too much between inlet and outlet for the effectiveness-NTU method: the fluid boils, condenses or passes the critical region in a part of the exchanger. Use a discretized exchanger such as GenericDistributed_HX. If the fluid boils or condenses in the whole exchanger, set cp_1 to a very large value.",
    AssertionLevel.warning);
  assert(noEvent(abs(dh_2) <= 2*cp_2*(abs(T_iso_2 - T_in_2) + 1) and abs(dh_2) >= 0.5*cp_2*(abs(T_iso_2 - T_in_2) - 1)), "The heat capacity of side 2 changes too much between inlet and outlet for the effectiveness-NTU method: the fluid boils, condenses or passes the critical region in a part of the exchanger. Use a discretized exchanger such as GenericDistributed_HX. If the fluid boils or condenses in the whole exchanger, set cp_2 to a very large value.",
    AssertionLevel.warning);

  // Side 1 port definitions
  m_flow_1 = port_a1.m_flow;
  port_a1.m_flow + port_b1.m_flow = 0;
  port_a1.p - port_b1.p = R_1*m_flow_1;
  port_a1.h_outflow = inStream(port_b1.h_outflow) - dh_1;
  port_b1.h_outflow = inStream(port_a1.h_outflow) - dh_1;
  port_a1.Xi_outflow = inStream(port_b1.Xi_outflow);
  port_b1.Xi_outflow = inStream(port_a1.Xi_outflow);
  port_a1.C_outflow = inStream(port_b1.C_outflow);
  port_b1.C_outflow = inStream(port_a1.C_outflow);

  // Side 2 port definitions
  m_flow_2 = port_a2.m_flow;
  port_a2.m_flow + port_b2.m_flow = 0;
  port_a2.p - port_b2.p = R_2*m_flow_2;
  port_a2.h_outflow = inStream(port_b2.h_outflow) + dh_2;
  port_b2.h_outflow = inStream(port_a2.h_outflow) + dh_2;
  port_a2.Xi_outflow = inStream(port_b2.Xi_outflow);
  port_b2.Xi_outflow = inStream(port_a2.Xi_outflow);
  port_a2.C_outflow = inStream(port_b2.C_outflow);
  port_b2.C_outflow = inStream(port_a2.C_outflow);

  annotation (
    defaultComponentName="hx",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,60},{100,-60}},
          lineColor={0,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Line(points={{-88,-40},{-60,-40},{-30,0},{0,-40},{30,0},{60,-40},{88,-40}},
            color={28,108,200}),
        Line(points={{-88,40},{-30,40},{0,0},{30,40},{88,40}}, color={238,46,47}),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Steady heat exchanger for system models: the heat flow follows from a given <code>UA</code>, the two inlet temperatures and the effectiveness of the chosen flow arrangement. Either side may be the hot one: <code>Q_flow</code> &gt; 0 is heat going from side 1 to side 2.</p>
<h4>Equations</h4>
<pre>
C = abs(m_flow)*cp                      for each side
NTU = UA/C_min
epsilon = f(NTU, C_min/C_max)           relation of the arrangement
Q_flow = epsilon*C_min*(T_in_1 - T_in_2)
</pre>
<h4>Assumptions and limits</h4>
<ul>
<li>No heat or mass is stored, in the fluids or in a wall.</li>
<li>The specific heat capacity of each fluid is that at its inlet. The heat flow then follows directly from the inlets, without iteration, also at rest and with equal inlet temperatures. Where the heat capacity changes much along the exchanger, give the mean one as <code>cp_1</code> or <code>cp_2</code>.</li>
<li>A fluid that boils or condenses from inlet to outlet has an infinite heat capacity: give <code>cp_1</code> or <code>cp_2</code> a very large value such as 1e10, and keep its flow large enough that it does not boil or condense completely. A medium that has no heat capacity in the two-phase region stops the run with a message if no value is given. A fluid that starts or ends its phase change inside the exchanger is not covered, nor is one whose mean heat capacity between inlet and outlet is more than about a factor of 2 from the value used: a warning says so, and the heat flow is then wrong although both sides exchange the same heat. Use <a href=\"modelica://TRANSFORM.HeatExchangers.GenericDistributed_HX\">GenericDistributed_HX</a> then.</li>
<li>When a stream comes to rest the heat flow goes to zero. The outlet enthalpy of that stream is then its limit for a very small flow.</li>
<li>Reversed flow: the fluid that arrives is always the inlet, whichever port it comes from. If one of the two streams reverses, counter flow becomes parallel flow and the reverse, as in <a href=\"modelica://TRANSFORM.HeatExchangers.LMTD_HX_Q\">LMTD_HX_Q</a>. Cross flow and one shell pass keep their relation. Several shell passes have no relation for this case: they keep that of the design direction, with a warning.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Choose the arrangement as <code>EffectivenessNTU</code>. <code>ConcentricTube</code> is parallel flow unless <code>counterflow = true</code>, which the default of this model sets. Port a is the inlet of each side in the design direction for every arrangement.</li>
<li><code>Crossflow</code> asks whether the stream with the smaller or the larger heat capacity rate is mixed, not which side. Set it for the rates of your case; it does not follow if the rates change places.</li>
<li>Give either <code>UA</code>, or <code>U</code> and <code>surfaceArea</code>.</li>
<li><code>R_1</code> and <code>R_2</code> give a pressure loss in proportion to the flow. For a loss that grows with the square of the flow, leave them small and connect <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.NominalLoss\">NominalLoss</a> in front of the exchanger, with the pressure loss of that side at a known flow through all its tubes.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatExchangers/EffectivenessNTU_HX.html\">Heat exchanger with given conductance, effectiveness method</a> (web page).</p>
</html>"));
end EffectivenessNTU_HX;
