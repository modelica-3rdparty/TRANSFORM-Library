within TRANSFORM.HeatExchangers;
model Simple_HX "Heat exchanger model with a specified UA"
import TRANSFORM.Math.linspace_1D;
import TRANSFORM.Math.linspaceRepeat_1D;

  replaceable package Medium_1 = Modelica.Media.Interfaces.PartialMedium "Fluid 1 medium"
    annotation (choicesAllMatching=true);
  replaceable package Medium_2 = Modelica.Media.Interfaces.PartialMedium "Fluid 2 medium"
    annotation (choicesAllMatching=true);

    parameter Integer nV = 1 "Number of fluid volumes on each side";

  parameter Boolean counterCurrent=true
    "= true for counter flow, false for parallel flow; inlets at port a"
    annotation (Evaluate=true);

  input SI.Volume V_1 "Volume of fluid 1, all nV volumes together" annotation(Dialog(group="Inputs"));
  input SI.Volume V_2 "Volume of fluid 2, all nV volumes together" annotation(Dialog(group="Inputs"));

  input SI.ThermalConductance UA "Overall heat transfer conductance" annotation(Dialog(group="Inputs"));
  // CF used to default to logMean(T_a_start_1 - T_b_start_1, T_b_start_2 - T_a_start_2)/nV: a
  // temperature, not a factor, that scaled UA by that many kelvin whenever both sides' outlet start
  // temperatures differed from their inlet ones, and made results depend on start values.
  input SItf.NonDim CF = 1 "Correction factor on UA, e.g. to account for well-mixed volumes" annotation(Dialog(group="Inputs"));
  input SItf.NonDim CFs[nV]=fill(
      CF,
      nV) "Correction factor of each volume, if non-uniform"  annotation(Dialog(group="Inputs"));

// Initialization: Fluid 1
  parameter SI.AbsolutePressure[nV] ps_start_1=linspace_1D(
      p_a_start_1,
      p_b_start_1,
      nV) "Pressure" annotation (Dialog(tab="Initialization: Fluid 1",
        group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_a_start_1=Medium_1.p_default
    "Pressure at port a" annotation (Dialog(tab="Initialization: Fluid 1", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_b_start_1= p_a_start_1 + (if m_flow_start_1 > 0 then -1e3 elseif m_flow_start_1 < 0 then 1e3 else 0)
    "Pressure at port b" annotation (Dialog(tab="Initialization: Fluid 1", group="Start Value: Absolute Pressure"));
  parameter Boolean use_Ts_start_1=true
    "Use T_start if true, otherwise h_start" annotation (Evaluate=true, Dialog(
        tab="Initialization: Fluid 1", group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_1[nV]=linspace_1D(
      T_a_start_1,
      T_b_start_1,
      nV) "Temperature" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Temperature",
      enable=use_Ts_start_1));
  parameter SI.Temperature T_a_start_1=Medium_1.T_default
    "Temperature at port a" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Temperature",
      enable=use_Ts_start_1));
  parameter SI.Temperature T_b_start_1=T_a_start_1
    "Temperature at port b" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Temperature",
      enable=use_Ts_start_1));
  parameter SI.SpecificEnthalpy[nV] hs_start_1=if not
      use_Ts_start_1 then linspace_1D(
      h_a_start_1,
      h_b_start_1,
      nV) else {Medium_1.specificEnthalpy_pTX(
      ps_start_1[i],
      Ts_start_1[i],
      Xs_start_1[i, 1:Medium_1.nX]) for i in 1:nV}
    "Specific enthalpy" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_1));
  parameter SI.SpecificEnthalpy h_a_start_1=
      Medium_1.specificEnthalpy_pTX(
      p_a_start_1,
      T_a_start_1,
      X_a_start_1) "Specific enthalpy at port a" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_1));
  parameter SI.SpecificEnthalpy h_b_start_1=
      Medium_1.specificEnthalpy_pTX(
      p_b_start_1,
      T_b_start_1,
      X_b_start_1) "Specific enthalpy at port b" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_1));
  parameter SI.MassFraction Xs_start_1[nV,Medium_1.nX]=
      linspaceRepeat_1D(
      X_a_start_1,
      X_b_start_1,
      nV) "Mass fraction" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Species Mass Fraction",
      enable=Medium_1.nXi > 0));
  parameter SI.MassFraction X_a_start_1[Medium_1.nX]=Medium_1.X_default
    "Mass fraction at port a" annotation (Dialog(tab="Initialization: Fluid 1",
        group="Start Value: Species Mass Fraction"));
  parameter SI.MassFraction X_b_start_1[Medium_1.nX]=X_a_start_1
    "Mass fraction at port b" annotation (Dialog(tab="Initialization: Fluid 1",
        group="Start Value: Species Mass Fraction"));
  parameter SItf.ExtraProperty Cs_start_1[nV,Medium_1.nC]=
      linspaceRepeat_1D(
      C_a_start_1,
      C_b_start_1,
      nV) "Mass-specific value" annotation (Dialog(
      tab="Initialization: Fluid 1",
      group="Start Value: Trace Substances",
      enable=Medium_1.nC > 0));
  parameter SItf.ExtraProperty C_a_start_1[Medium_1.nC]=fill(0,
      Medium_1.nC) "Mass-specific value at port a" annotation (Dialog(tab="Initialization: Fluid 1",
        group="Start Value: Trace Substances"));
  parameter SItf.ExtraProperty C_b_start_1[Medium_1.nC]=C_a_start_1
    "Mass-specific value at port b" annotation (Dialog(tab="Initialization: Fluid 1",
        group="Start Value: Trace Substances"));
  parameter SI.MassFlowRate m_flow_start_1=0 "Mass flow rate"
    annotation (Dialog(tab="Initialization: Fluid 1"));

// Initialization: Fluid 2
  parameter SI.AbsolutePressure[nV] ps_start_2=linspace_1D(
      p_a_start_2,
      p_b_start_2,
      nV) "Pressure" annotation (Dialog(tab="Initialization: Fluid 2",
        group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_a_start_2=Medium_2.p_default
    "Pressure at port a" annotation (Dialog(tab="Initialization: Fluid 2", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_b_start_2= p_a_start_2 + (if m_flow_start_2 > 0 then -2e3 elseif m_flow_start_2 < 0 then 2e3 else 0)
    "Pressure at port b" annotation (Dialog(tab="Initialization: Fluid 2", group="Start Value: Absolute Pressure"));
  parameter Boolean use_Ts_start_2=true
    "Use T_start if true, otherwise h_start" annotation (Evaluate=true, Dialog(
        tab="Initialization: Fluid 2", group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_2[nV]=linspace_1D(
      T_a_start_2,
      T_b_start_2,
      nV) "Temperature" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Temperature",
      enable=use_Ts_start_2));
  parameter SI.Temperature T_a_start_2=Medium_2.T_default
    "Temperature at port a" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Temperature",
      enable=use_Ts_start_2));
  parameter SI.Temperature T_b_start_2=T_a_start_2
    "Temperature at port b" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Temperature",
      enable=use_Ts_start_2));
  parameter SI.SpecificEnthalpy[nV] hs_start_2=if not
      use_Ts_start_2 then linspace_1D(
      h_a_start_2,
      h_b_start_2,
      nV) else {Medium_2.specificEnthalpy_pTX(
      ps_start_2[i],
      Ts_start_2[i],
      Xs_start_2[i, 1:Medium_2.nX]) for i in 1:nV}
    "Specific enthalpy" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_2));
  parameter SI.SpecificEnthalpy h_a_start_2=
      Medium_2.specificEnthalpy_pTX(
      p_a_start_2,
      T_a_start_2,
      X_a_start_2) "Specific enthalpy at port a" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_2));
  parameter SI.SpecificEnthalpy h_b_start_2=
      Medium_2.specificEnthalpy_pTX(
      p_b_start_2,
      T_b_start_2,
      X_b_start_2) "Specific enthalpy at port b" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_2));
  parameter SI.MassFraction Xs_start_2[nV,Medium_2.nX]=
      linspaceRepeat_1D(
      X_a_start_2,
      X_b_start_2,
      nV) "Mass fraction" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Species Mass Fraction",
      enable=Medium_2.nXi > 0));
  parameter SI.MassFraction X_a_start_2[Medium_2.nX]=Medium_2.X_default
    "Mass fraction at port a" annotation (Dialog(tab="Initialization: Fluid 2",
        group="Start Value: Species Mass Fraction"));
  parameter SI.MassFraction X_b_start_2[Medium_2.nX]=X_a_start_2
    "Mass fraction at port b" annotation (Dialog(tab="Initialization: Fluid 2",
        group="Start Value: Species Mass Fraction"));
  parameter SItf.ExtraProperty Cs_start_2[nV,Medium_2.nC]=
      linspaceRepeat_1D(
      C_a_start_2,
      C_b_start_2,
      nV) "Mass-specific value" annotation (Dialog(
      tab="Initialization: Fluid 2",
      group="Start Value: Trace Substances",
      enable=Medium_2.nC > 0));
  parameter SItf.ExtraProperty C_a_start_2[Medium_2.nC]=fill(0,
      Medium_2.nC) "Mass-specific value at port a" annotation (Dialog(tab="Initialization: Fluid 2",
        group="Start Value: Trace Substances"));
  parameter SItf.ExtraProperty C_b_start_2[Medium_2.nC]=C_a_start_2
    "Mass-specific value at port b" annotation (Dialog(tab="Initialization: Fluid 2",
        group="Start Value: Trace Substances"));
    parameter SI.MassFlowRate m_flow_start_2=0 "Mass flow rate"
    annotation (Dialog(tab="Initialization: Fluid 2"));
// End Initialization

  TRANSFORM.Fluid.Interfaces.FluidPort_State port_a1(
    redeclare package Medium = Medium_1,
    m_flow(start=m_flow_start_1),
    p(start=volume_1[1].p_start),
    h_outflow(start=volume_1[1].h_start)) "Fluid 1 port a (design inlet)" annotation (Placement(transformation(
          extent={{-110,30},{-90,50}}), iconTransformation(extent={{-110,30},{-90,
            50}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b1(redeclare package Medium =
        Medium_1, m_flow(start=-m_flow_start_1)) "Fluid 1 port b (design outlet)" annotation (Placement(
        transformation(extent={{90,30},{110,50}}), iconTransformation(extent={{90,
            30},{110,50}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_State port_a2(
    redeclare package Medium = Medium_2,
    m_flow(start=m_flow_start_2),
    p(start=volume_2[1].p_start),
    h_outflow(start=volume_2[1].h_start)) "Fluid 2 port a (design inlet)" annotation (Placement(transformation(
          extent={{90,-50},{110,-30}}), iconTransformation(extent={{90,-50},{110,
            -30}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b2(redeclare package Medium =
        Medium_2, m_flow(start=-m_flow_start_2)) "Fluid 2 port b (design outlet)" annotation (Placement(
        transformation(extent={{-110,-50},{-90,-30}}), iconTransformation(
          extent={{-110,-50},{-90,-30}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_1[nV](
    redeclare package Medium = Medium_1,
    each energyDynamics=energyDynamics_1,
    p_start=ps_start_1,
    each use_T_start=false,
    T_start=Ts_start_1,
    h_start=hs_start_1,
    X_start=Xs_start_1,
    C_start=Cs_start_1,
    redeclare model Geometry =
        Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (
          each V=V_1/nV),
    each use_HeatPort=true) "Volumes of fluid 1"
    annotation (Placement(transformation(extent={{-40,30},{-20,50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_1[nV](
      redeclare package Medium = Medium_1, each R=R_1/nV) "Flow resistances of fluid 1"
    annotation (Placement(transformation(extent={{20,30},{40,50}})));
  TRANSFORM.Fluid.Volumes.SimpleVolume volume_2[nV](
    redeclare package Medium = Medium_2,
    each energyDynamics=energyDynamics_2,
    p_start=ps_start_2,
    each use_T_start=false,
    T_start=Ts_start_2,
    h_start=hs_start_2,
    X_start=Xs_start_2,
    C_start=Cs_start_2,
    redeclare model Geometry =
        Fluid.ClosureRelations.Geometry.Models.LumpedVolume.GenericVolume (
          each V=V_2/nV),
    each use_HeatPort=true) "Volumes of fluid 2"
    annotation (Placement(transformation(extent={{40,-30},{20,-50}})));
  TRANSFORM.Fluid.FittingsAndResistances.SpecifiedResistance resistance_2[nV](
      redeclare package Medium = Medium_2, each R=R_2/nV) "Flow resistances of fluid 2"
    annotation (Placement(transformation(extent={{-20,-50},{-40,-30}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_a1(redeclare package Medium =
               Medium_1) "Fluid 1 temperature at port_a1"
    annotation (Placement(transformation(extent={{-80,30},{-60,50}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_b1(redeclare package Medium =
               Medium_1) "Fluid 1 temperature at port_b1"
    annotation (Placement(transformation(extent={{60,30},{80,50}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_a2(redeclare package Medium =
               Medium_2) "Fluid 2 temperature at port_a2"
    annotation (Placement(transformation(extent={{80,-50},{60,-30}})));
  TRANSFORM.Fluid.Sensors.TemperatureTwoPort sensor_T_b2(redeclare package Medium =
               Medium_2) "Fluid 2 temperature at port_b2"
    annotation (Placement(transformation(extent={{-60,-50},{-80,-30}})));
  HeatAndMassTransfer.Resistances.Heat.Specified_Resistance heatTransfer[nV](
      R_val=R_val) "Thermal resistance between each pair of volumes"
                  annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  // Equal start pressures, also if equal only up to rounding, give 1 Pa/(kg/s) or less, not 0: with a resistance of zero between two volumes the flow is dp/0.
  input SItf.HydraulicResistance R_1=if abs(m_flow_start_1) > 0 then (if abs(p_a_start_1-p_b_start_1) > 1e-9*p_a_start_1 then (p_a_start_1-p_b_start_1)/m_flow_start_1 else dp_unit/max(m_flow_unit, abs(m_flow_start_1))) else 1e3 "Hydraulic resistance of fluid 1"
    annotation (Dialog(group="Inputs"));
  input SItf.HydraulicResistance R_2=if abs(m_flow_start_2) > 0 then (if abs(p_a_start_2-p_b_start_2) > 1e-9*p_a_start_2 then (p_a_start_2-p_b_start_2)/m_flow_start_2 else dp_unit/max(m_flow_unit, abs(m_flow_start_2))) else 2e3 "Hydraulic resistance of fluid 2"
    annotation (Dialog(group="Inputs"));

  SI.Power Q_flow = sum(heatTransfer.port_a.Q_flow) "Heat flow rate from fluid 1 to fluid 2";

  parameter Modelica.Fluid.Types.Dynamics energyDynamics_1=Modelica.Fluid.Types.Dynamics.DynamicFreeInitial
    "Formulation of fluid 1 energy balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Modelica.Fluid.Types.Dynamics energyDynamics_2=energyDynamics_1
    "Formulation of fluid 2 energy balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  input SI.ThermalResistance R_val[nV]={1/max(Modelica.Constants.eps, UA/nV*CFs[i]) for i in 1:nV} "Thermal resistance between each pair of volumes"
    annotation (Dialog(group="Inputs"));
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
protected
  constant SI.PressureDifference dp_unit=1 "Unit of the pressure loss at equal start pressures";
  constant SI.MassFlowRate m_flow_unit=1 "Unit of the flow rate at equal start pressures";
equation

  connect(heatTransfer.port_a, volume_1.heatPort);
  if counterCurrent then
      for i in 1:nV loop
      connect(heatTransfer[i].port_b, volume_2[nV - i + 1].heatPort);
      end for;
  else
    connect(heatTransfer.port_b, volume_2.heatPort);
  end if;

  connect(sensor_T_a1.port_b, volume_1[1].port_a);
  connect(volume_1[1].port_b, resistance_1[1].port_a);
  for i in 2:nV loop
    connect(resistance_1[i - 1].port_b, volume_1[i].port_a);
    connect(volume_1[i].port_b, resistance_1[i].port_a);
  end for;
  connect(resistance_1[nV].port_b, sensor_T_b1.port_a);

  connect(sensor_T_a2.port_b, volume_2[1].port_a);
  connect(volume_2[1].port_b, resistance_2[1].port_a);
  for i in 2:nV loop
    connect(resistance_2[i - 1].port_b, volume_2[i].port_a);
    connect(volume_2[i].port_b, resistance_2[i].port_a);
  end for;
  connect(resistance_2[nV].port_b, sensor_T_b2.port_a);

  connect(port_a1, sensor_T_a1.port_a)
    annotation (Line(points={{-100,40},{-80,40}}, color={0,127,255}));
  connect(sensor_T_b1.port_b, port_b1)
    annotation (Line(points={{80,40},{100,40}}, color={0,127,255}));
  connect(port_a2, sensor_T_a2.port_a)
    annotation (Line(points={{100,-40},{80,-40}}, color={0,127,255}));
  connect(sensor_T_b2.port_b, port_b2)
    annotation (Line(points={{-80,-40},{-100,-40}}, color={0,127,255}));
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
<p>Two fluids, each a row of <code>nV</code> well-mixed volumes, that exchange heat through a given <code>UA</code>. The fluid stores heat; a wall is not included.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Each volume exchanges heat at its mixed outlet temperature. With few volumes the exchanger therefore transfers less heat than the log mean relation gives for the same <code>UA</code>; raise <code>nV</code>, or correct with <code>CF</code>.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Unless <code>R_1</code> and <code>R_2</code> are set, the start values also fix the pressure drop for the whole run: each resistance is the start pressure difference over the start flow. Equal start pressures give almost no loss: 1 Pa/(kg/s), and less for start flows above 1 kg/s. With a start flow of zero it is that of the default pressure difference at 1 kg/s; set <code>R_1</code> and <code>R_2</code> then.</li>
<li><code>R_1</code> and <code>R_2</code> give a pressure loss in proportion to the flow. For a loss that grows with the square of the flow, set them small and connect <a href=\"modelica://TRANSFORM.Fluid.FittingsAndResistances.NominalLoss\">NominalLoss</a> in front of the exchanger, with the pressure loss of that side at a known flow through all its tubes.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatExchangers/Simple_HX.html\">Heat exchanger with given conductance and stored heat</a> (web page).</p>
</html>"));
end Simple_HX;
