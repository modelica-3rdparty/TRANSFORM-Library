within TRANSFORM.HeatExchangers.Examples;
model EffectivenessNTU_HX_Test "Counter flow oil cooler by the effectiveness-NTU method and by the log mean temperature difference"
  extends TRANSFORM.Icons.Example;
  package Oil = Modelica.Media.Water.ConstantPropertyLiquidWater (
      mediumName="Engine oil, constant cp", cp_const=2131, cv_const=2131) "Hot side, constant heat capacity";
  package Water = Modelica.Media.Water.ConstantPropertyLiquidWater (
      mediumName="Water, constant cp", cp_const=4178, cv_const=4178) "Cold side, constant heat capacity";
  Modelica.Blocks.Sources.Ramp m_flow_oil(
    height=0.4,
    duration=80,
    offset=0.1,
    startTime=10) "Flow of the oil"
    annotation (Placement(transformation(extent={{-100,40},{-80,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T oil_inlet(
    redeclare package Medium = Oil,
    use_m_flow_in=true,
    T=373.15,
    nPorts=1) "Hot oil to the effectiveness-NTU exchanger"
    annotation (Placement(transformation(extent={{-60,40},{-40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT oil_outlet(
    redeclare package Medium = Oil,
    p=100000,
    T=333.15,
    nPorts=1) "Cooled oil of the effectiveness-NTU exchanger"
    annotation (Placement(transformation(extent={{60,40},{40,60}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_inlet(
    redeclare package Medium = Water,
    m_flow=0.2,
    T=303.15,
    nPorts=1) "Cold water to the effectiveness-NTU exchanger"
    annotation (Placement(transformation(extent={{60,10},{40,30}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_outlet(
    redeclare package Medium = Water,
    p=100000,
    T=313.15,
    nPorts=1) "Heated water of the effectiveness-NTU exchanger"
    annotation (Placement(transformation(extent={{-60,10},{-40,30}})));
  TRANSFORM.HeatExchangers.EffectivenessNTU_HX hx(
    redeclare package Medium_1 = Oil,
    redeclare package Medium_2 = Water,
    U=38.1,
    surfaceArea=5.178,
    m_flow_start_1=m_flow_oil.offset,
    m_flow_start_2=water_inlet.m_flow) "Oil cooler, effectiveness-NTU method"
    annotation (Placement(transformation(extent={{-10,25},{10,45}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T oil_inlet_LMTD(
    redeclare package Medium = Oil,
    use_m_flow_in=true,
    T=373.15,
    nPorts=1) "Hot oil to the log mean exchanger"
    annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT oil_outlet_LMTD(
    redeclare package Medium = Oil,
    p=100000,
    T=333.15,
    nPorts=1) "Cooled oil of the log mean exchanger"
    annotation (Placement(transformation(extent={{60,-30},{40,-10}})));
  TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T water_inlet_LMTD(
    redeclare package Medium = Water,
    m_flow=0.2,
    T=303.15,
    nPorts=1) "Cold water to the log mean exchanger"
    annotation (Placement(transformation(extent={{60,-60},{40,-40}})));
  TRANSFORM.Fluid.BoundaryConditions.Boundary_pT water_outlet_LMTD(
    redeclare package Medium = Water,
    p=100000,
    T=313.15,
    nPorts=1) "Heated water of the log mean exchanger"
    annotation (Placement(transformation(extent={{-60,-60},{-40,-40}})));
  TRANSFORM.HeatExchangers.LMTD_HX_Q lmtd_HX(
    redeclare package Medium_1 = Oil,
    redeclare package Medium_2 = Water,
    UA0=38.1*5.178,
    m_flow_start_1=m_flow_oil.offset,
    m_flow_start_2=water_inlet_LMTD.m_flow,
    T_start_1=oil_outlet_LMTD.T,
    T_start_2=water_outlet_LMTD.T) "The same oil cooler, log mean temperature difference"
    annotation (Placement(transformation(extent={{-10,-45},{10,-25}})));
  TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(
    n=4,
    x={hx.Q_flow,hx.T_out_1,hx.T_out_2,hx.epsilon},
    x_reference={lmtd_HX.Q_flow,lmtd_HX.sensor_T_b1.T,lmtd_HX.sensor_T_b2.T,lmtd_HX.Q_flow/(hx.C_min*(oil_inlet.T - water_inlet.T))}) "The reference values are those of the log mean exchanger"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
equation
  connect(m_flow_oil.y, oil_inlet.m_flow_in) annotation (Line(points={{-79,50},{-70,50},{-70,58},{-60,58}}, color={0,0,127}));
  connect(m_flow_oil.y, oil_inlet_LMTD.m_flow_in) annotation (Line(points={{-79,50},{-70,50},{-70,-12},{-60,-12}}, color={0,0,127}));
  connect(oil_inlet.ports[1], hx.port_a1) annotation (Line(points={{-40,50},{-20,50},{-20,39},{-10,39}}, color={0,127,255}));
  connect(hx.port_b1, oil_outlet.ports[1]) annotation (Line(points={{10,39},{20,39},{20,50},{40,50}}, color={0,127,255}));
  connect(water_inlet.ports[1], hx.port_a2) annotation (Line(points={{40,20},{20,20},{20,31},{10,31}}, color={0,127,255}));
  connect(hx.port_b2, water_outlet.ports[1]) annotation (Line(points={{-10,31},{-20,31},{-20,20},{-40,20}}, color={0,127,255}));
  connect(oil_inlet_LMTD.ports[1], lmtd_HX.port_a1) annotation (Line(points={{-40,-20},{-20,-20},{-20,-31},{-10,-31}}, color={0,127,255}));
  connect(lmtd_HX.port_b1, oil_outlet_LMTD.ports[1]) annotation (Line(points={{10,-31},{20,-31},{20,-20},{40,-20}}, color={0,127,255}));
  connect(water_inlet_LMTD.ports[1], lmtd_HX.port_a2) annotation (Line(points={{40,-50},{20,-50},{20,-39},{10,-39}}, color={0,127,255}));
  connect(lmtd_HX.port_b2, water_outlet_LMTD.ports[1]) annotation (Line(points={{-10,-39},{-20,-39},{-20,-50},{-40,-50}}, color={0,127,255}));
  annotation (
    experiment(StopTime=100, __Dymola_NumberOfIntervals=100),
    Documentation(info="<html>
<p>Hot oil is cooled by water in counter flow, once with the effectiveness-NTU exchanger and once with the log mean exchanger of the same conductance. The oil flow rises from 0.1 to 0.5 kg/s, so that its heat capacity rate is first the smaller and then the larger one of the two.</p>
<h4>What to look at</h4>
<ul>
<li><code>hx.Q_flow</code> and <code>lmtd_HX.Q_flow</code>: with constant heat capacities both methods give the same heat flow.</li>
<li><code>hx.epsilon</code>: the effectiveness is lowest where the two heat capacity rates are equal.</li>
</ul>
</html>"));
end EffectivenessNTU_HX_Test;
