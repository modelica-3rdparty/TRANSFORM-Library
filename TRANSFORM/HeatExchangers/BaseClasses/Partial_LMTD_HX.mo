within TRANSFORM.HeatExchangers.BaseClasses;
partial model Partial_LMTD_HX "Base model of the log mean heat exchangers"
  replaceable package Medium_1 = Modelica.Media.Interfaces.PartialMedium "Side 1 medium (hot side)"
    annotation (choicesAllMatching=true);
  replaceable package Medium_2 = Modelica.Media.Interfaces.PartialMedium "Side 2 medium (cold side)"
    annotation (choicesAllMatching=true);

  parameter Boolean counterCurrent=true
    "= true for counter flow, false for parallel flow; inlets at port a"
    annotation (Evaluate=true);

  parameter Modelica.Fluid.Types.Dynamics energyDynamics=Modelica.Fluid.Types.Dynamics.SteadyState
    "Balances of the two internal volumes (zero size, so steady state by default)"
    annotation (Evaluate=true, Dialog(tab="Advanced"));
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

  SI.Power Q_flow "Heat flow rate from side 1 to side 2";
  SI.ThermalConductance UA "Overall heat transfer conductance";
  SI.TemperatureDifference dT_LM "Log mean temperature difference";

  TRANSFORM.Fluid.Interfaces.FluidPort_State port_a1(
    redeclare package Medium = Medium_1,
    m_flow(start=m_flow_start_1),
    p(start=volume_1.p_start),
    h_outflow(start=volume_1.h_start)) "Side 1 port a (inlet)" annotation (Placement(transformation(
          extent={{-110,30},{-90,50}}), iconTransformation(extent={{-110,30},{-90,
            50}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b1(redeclare package Medium =
        Medium_1, m_flow(start=-m_flow_start_1)) "Side 1 port b (outlet)" annotation (Placement(
        transformation(extent={{90,30},{110,50}}), iconTransformation(extent={{90,
            30},{110,50}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_State port_a2(
    redeclare package Medium = Medium_2,
    m_flow(start=m_flow_start_2),
    p(start=volume_2.p_start)) "Side 2 port a (inlet)" annotation (Placement(transformation(extent={{90,
            -50},{110,-30}}), iconTransformation(extent={{90,-50},{110,-30}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b2(redeclare package Medium =
        Medium_2, m_flow(start=-m_flow_start_2)) "Side 2 port b (outlet)" annotation (Placement(
        transformation(extent={{-110,-50},{-90,-30}}), iconTransformation(
          extent={{-110,-50},{-90,-30}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_1(
    redeclare package Medium = Medium_1,
    energyDynamics=energyDynamics,
    p_start=p_start_1,
    T_start=T_start_1,
    redeclare model Geometry =
        Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume,
    use_HeatPort=true) "Side 1 fluid"
    annotation (Placement(transformation(extent={{-40,50},{-20,30}})));
  Fluid.FittingsAndResistances.SpecifiedResistance resistance_1(redeclare package Medium =
                       Medium_1, R=R_1) "Side 1 flow resistance"
    annotation (Placement(transformation(extent={{20,30},{40,50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow boundary_1(use_port=
        true) "Heat flow into the side 1 fluid" annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={-30,70})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_2(
    redeclare package Medium = Medium_2,
    energyDynamics=energyDynamics,
    p_start=p_start_2,
    T_start=T_start_2,
    redeclare model Geometry =
        Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume,
    use_HeatPort=true) "Side 2 fluid"
    annotation (Placement(transformation(extent={{40,-30},{20,-50}})));
  TRANSFORM.HeatAndMassTransfer.BoundaryConditions.Heat.HeatFlow boundary_2(use_port=
        true) "Heat flow into the side 2 fluid" annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={30,-10})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_2(
      redeclare package Medium = Medium_2, R=R_2) "Side 2 flow resistance"
    annotation (Placement(transformation(extent={{-20,-50},{-40,-30}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_a1(redeclare package Medium =
               Medium_1) "Side 1 temperature at port_a1"
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_b1(redeclare package Medium =
               Medium_1) "Side 1 temperature at port_b1"
    annotation (Placement(transformation(extent={{60,30},{80,50}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_a2(redeclare package Medium =
               Medium_2) "Side 2 temperature at port_a2"
    annotation (Placement(transformation(extent={{80,-50},{60,-30}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_b2(redeclare package Medium =
               Medium_2) "Side 2 temperature at port_b2"
    annotation (Placement(transformation(extent={{-60,-50},{-80,-30}})));
  Modelica.Blocks.Sources.RealExpression boundary_2_input(y=Q_flow) "Heat flow rate into side 2"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  Modelica.Blocks.Sources.RealExpression boundary_1_input(y=-Q_flow) "Heat flow rate into side 1"
    annotation (Placement(transformation(extent={{10,70},{-10,90}})));

  input SItf.HydraulicResistance R_1=1 "Side 1 hydraulic resistance"
    annotation (Dialog(group="Inputs"));
  input SItf.HydraulicResistance R_2=1 "Side 2 hydraulic resistance"
    annotation (Dialog(group="Inputs"));

  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
protected
  parameter SI.TemperatureDifference small_dT=1 "small_dT of logMean";
  SI.TemperatureDifference dT_UA=dT_LM "dT_LM for the calculation of Q_flow or UA";
equation

  Q_flow = UA*dT_UA;
  if counterCurrent then
    dT_LM = TRANSFORM.HeatExchangers.Utilities.Functions.logMean(sensor_T_a1.T -
      sensor_T_b2.T, sensor_T_b1.T - sensor_T_a2.T, small_dT);
  else
    dT_LM = TRANSFORM.HeatExchangers.Utilities.Functions.logMean(sensor_T_a1.T -
      sensor_T_a2.T, sensor_T_b1.T - sensor_T_b2.T, small_dT);
  end if;

  connect(volume_1.port_b, resistance_1.port_a)
    annotation (Line(points={{-24,40},{23,40}}, color={0,127,255}));
  connect(volume_1.heatPort, boundary_1.port)
    annotation (Line(points={{-30,46},{-30,60}}, color={191,0,0}));
  connect(volume_2.port_b, resistance_2.port_a)
    annotation (Line(points={{24,-40},{-23,-40}}, color={0,127,255}));
  connect(boundary_2.port, volume_2.heatPort)
    annotation (Line(points={{30,-20},{30,-34}}, color={191,0,0}));
  connect(port_a1, sensor_T_a1.port_a)
    annotation (Line(points={{-100,40},{-80,40}}, color={0,127,255}));
  connect(sensor_T_a1.port_b, volume_1.port_a)
    annotation (Line(points={{-60,40},{-36,40}}, color={0,127,255}));
  connect(resistance_1.port_b, sensor_T_b1.port_a)
    annotation (Line(points={{37,40},{60,40}}, color={0,127,255}));
  connect(sensor_T_b1.port_b, port_b1)
    annotation (Line(points={{80,40},{100,40}}, color={0,127,255}));
  connect(port_a2, sensor_T_a2.port_a)
    annotation (Line(points={{100,-40},{80,-40}}, color={0,127,255}));
  connect(sensor_T_a2.port_b, volume_2.port_a)
    annotation (Line(points={{60,-40},{36,-40}}, color={0,127,255}));
  connect(resistance_2.port_b, sensor_T_b2.port_a)
    annotation (Line(points={{-37,-40},{-60,-40}}, color={0,127,255}));
  connect(sensor_T_b2.port_b, port_b2)
    annotation (Line(points={{-80,-40},{-100,-40}}, color={0,127,255}));
  connect(boundary_2_input.y, boundary_2.Q_flow_ext)
    annotation (Line(points={{11,0},{30,0},{30,-6}}, color={0,0,127}));
  connect(boundary_1_input.y, boundary_1.Q_flow_ext)
    annotation (Line(points={{-11,80},{-30,80},{-30,74}}, color={0,0,127}));
  annotation (
    defaultComponentName="lmtd_HX",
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
<p>Base of the log mean heat exchangers: <code>Q_flow = UA*dT_LM</code>, with the log mean of the temperature differences at the two ends. <code>Q_flow</code> &gt; 0 is heat going from side 1 to side 2; either side may be the hot one.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>UA</code> and the specific heat of each fluid are constant along the exchanger. If a fluid starts to boil or condense inside it, the four end temperatures no longer give the right heat flow; use <a href=\"modelica://TRANSFORM.HeatExchangers.GenericDistributed_HX\">GenericDistributed_HX</a> instead.</li>
<li>In <code>LMTD_HX_Q</code>, where the temperature difference at one end falls below 0.01 K and below 1 % of the other one, <code>dT_LM</code> is smaller than the log mean and goes to zero with that difference, so the fluids never cross. See <a href=\"modelica://TRANSFORM.HeatExchangers.Utilities.Functions.logMean\">logMean</a>.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>R_1</code> and <code>R_2</code> give a pressure loss in proportion to the flow. For a loss that grows with the square of the flow, leave them small and connect <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.NominalLoss\">NominalLoss</a> in front of the exchanger, with the pressure loss of that side at a known flow through all its tubes.</li>
</ul>
</html>"));
end Partial_LMTD_HX;
