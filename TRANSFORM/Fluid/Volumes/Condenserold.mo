within TRANSFORM.Fluid.Volumes;
model Condenserold "Condenser model with a hotwell and built-in dimensions"
  extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume_wlevelold(
    redeclare replaceable package Medium =
        Modelica.Media.Water.WaterIF97_ph
      constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium,
    final V=V_hotwell + length*pi*diameter^2/4,
    level(min=level_min),
    level_start(min=level_min),
    use_T_start=false,
    T_start=Medium.saturationTemperature(p_start),
    h_start=Medium.bubbleEnthalpy(Medium.setSat_p(p_start)));
  import Modelica.Fluid.Types.Dynamics;
  parameter Dynamics energyDynamicsWall=Dynamics.FixedInitial
    "Formulation of tube wall energy balance"
    annotation (Dialog(tab="Initialization", group="Dynamics"));
  import Modelica.Constants.pi;
  replaceable package CoolMedium = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Cooling medium"
    annotation (choicesAllMatching);
  parameter Integer DrumOrientation=0 "0: Horizontal; 1: Vertical"
    annotation (Dialog(tab="General", group="Geometry"));
  parameter SI.Length diameter=1 "Shell cylinder diameter"
    annotation (Dialog(tab="General", group="Geometry"));
  parameter SI.Length length=5 "Shell cylinder length (along tubes)"
    annotation (Dialog(tab="General", group="Geometry"));
  parameter Integer N_tubes=1000 "# of parallel tubes"
    annotation (Dialog(tab="General", group="Geometry - cooling tubes"));
  parameter SI.Length tubelength=length "Effective tubelength (single tube)"
    annotation (Dialog(tab="General", group="Geometry - cooling tubes"));
  parameter SI.Length d_inner=0.016 "Inner diameter (single tube)"
    annotation (Dialog(tab="General", group="Geometry - cooling tubes"));
  parameter SI.Length d_outer=0.020 "Outer diameter (single tube)"
    annotation (Dialog(tab="General", group="Geometry - cooling tubes"));
  parameter SI.Volume V_hotwell=1.0 "Hotwell liquid volume"
    annotation (Dialog(tab="General", group="Geometry"));
  parameter SI.Area A_hotwell=1.0 "Hotwell surface area"
    annotation (Dialog(tab="General", group="Geometry"));
  final parameter SI.Area surfaceArea_inner=N_tubes*pi*tubelength*d_inner
    "Inner heat transfer area (total)";
  final parameter SI.Area surfaceArea_outer=N_tubes*pi*tubelength*d_outer
    "Outer heat transfer area (total)";
  final parameter SI.Area Afreeflow=tubelength*(diameter - d_outer*sqrt(N_tubes))
    "Outer free flow area";
  replaceable package MaterialWall =
      TRANSFORM.Media.Solids.CustomSolids.Lambda_fT_d_7763_cp_fT constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
                                            "Coolant wall material properties" annotation (
      choicesAllMatching=true);
  final parameter SI.Length level_max=if DrumOrientation == 0 then diameter
       else length
    "Highest level above the shell bottom";
  final parameter SI.Length level_min=min(-V_hotwell/A_hotwell, -1e-5)
    "Lowest level, at the hotwell bottom (negative)";
  constant SI.Area Aunit=1.0 "Unit area to match units of levels and volumes";
  parameter SI.CoefficientOfHeatTransfer alpha=1
    "Convection heat transfer coefficient";
  input SI.Acceleration g_n=Modelica.Constants.g_n "Gravitational acceleration"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  parameter SI.Temperature Twall_start=300 "Tube wall temperature start value"
    annotation (Dialog(tab="Initialization"));
  CoolMedium.ThermodynamicState state_coolingwater "Coolant state at drain_cool";
  SI.Volume V_liquid(start=V_hotwell + level_start*Aunit) "Liquid volume";
  SI.Power Q_cool "Heat flow rate to the coolant";
  SI.MassFlowRate m_flow "Steam mass flow rate into the shell";
  SI.Temperature Tcool_in "Cooling water inlet temperature";
  SI.Temperature Tcool_out "Cooling water outlet temperature";
  Modelica.Units.NonSI.Temperature_degC dT_lm
    "Log mean temperature difference, water side";
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall tubeWall(
    T_start=Twall_start,
    th=(d_outer - d_inner)/2,
    surfaceArea=N_tubes*pi*tubelength*(d_inner + d_outer)/2,
    energyDynamics=energyDynamicsWall,
    redeclare package Material = MaterialWall) "Tube wall"
                                       annotation (Placement(transformation(
        origin={0,10},
        extent={{-10,10},{10,-10}},
        rotation=180)));
  Interfaces.FluidPort_State feed(redeclare package Medium = Medium)
    "Steam inlet port at the shell pressure" annotation (Placement(transformation(extent={{-80,60},{-60,80}}),
        iconTransformation(extent={{-80,60},{-60,80}})));
  Interfaces.FluidPort_Flow drain_cool(redeclare package Medium = CoolMedium, h_outflow(start=
          CoolMedium.specificEnthalpy(CoolMedium.setState_pTX(
          2e5,
          if CoolMedium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(2e5, Twall_start - 5, true) else Twall_start - 5,
          CoolMedium.X_default))))
    "Coolant outlet port" annotation (Placement(transformation(extent={{100,-30},{120,
            -10}}),iconTransformation(extent={{100,-30},{120,-10}})));
  Interfaces.FluidPort_Flow feed_cool(redeclare package Medium = CoolMedium)
    "Coolant inlet port"
    annotation (Placement(transformation(extent={{100,30},{120,50}}),
        iconTransformation(extent={{100,30},{120,50}})));
  Interfaces.FluidPort_State drain(redeclare package Medium = Medium)
    "Condensate drain port at the hotwell bottom" annotation (Placement(transformation(extent={{-10,-110},{10,-90}}),
        iconTransformation(extent={{-10,-110},{10,-90}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_cool(use_port=
        true) "Mean coolant temperature for the tube heat transfer"
    annotation (Placement(transformation(extent={{55,2.5},{40,17.5}})));
  Modelica.Blocks.Sources.RealExpression T_coolant(y=tubeWall.material.T -
        dT_lm) "Wall temperature minus the log mean difference" annotation (Placement(transformation(extent={{80,0},{60,20}})));
  HeatAndMassTransfer.Resistances.Heat.Convection heatRes_outer(surfaceArea=
        surfaceArea_outer, alpha=alpha) "Convection from the shell fluid to the tubes" annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={-25,10})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_shell(use_port=
       true) "Shell fluid temperature for the tube heat transfer"
    annotation (Placement(transformation(extent={{-55,2.5},{-40,17.5}})));
  Modelica.Blocks.Sources.RealExpression T_condenser(y=medium.T) "Shell fluid temperature"
    annotation (Placement(transformation(extent={{-80,0},{-60,20}})));
  HeatAndMassTransfer.Resistances.Heat.ConvectionMedia heatRes_inner(
    dimensions={d_inner},
    redeclare model HeatTransferCoeff =
        HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region,
    redeclare package Medium = CoolMedium,
    states={if CoolMedium.mediumName == "R134a_ph" then coolantState(feed_cool.p, Tcool_state - 0.01, actualStream(drain_cool.Xi_outflow)) else CoolMedium.setState_pTX(feed_cool.p,
        Tcool_state - 0.01, actualStream(drain_cool.Xi_outflow))},
    m_flows={feed_cool.m_flow/N_tubes},
    dlengths={tubelength},
    surfaceAreas={surfaceArea_inner}) "Convection from the tubes to the coolant"
    annotation (Placement(transformation(extent={{13,0},{33,20}})));
  Media.BaseProperties2Phase mediaProps(redeclare package Medium = Medium,
      state=medium.state) "Two-phase properties of the shell fluid"
    annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
protected
  function coolantState "State of the coolant from pressure and temperature, for R134a not within 1 K of the boiling point"
    extends TRANSFORM.Icons.Function;
    input SI.AbsolutePressure p "Pressure";
    input SI.Temperature T "Temperature";
    input SI.MassFraction X[:] "Composition";
    output CoolMedium.ThermodynamicState state "State";
  algorithm
    state := CoolMedium.setState_pTX(p, if CoolMedium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T, true) else T, X);
    annotation (Inline=false, LateInline=false);
  end coolantState;
  SI.SpecificEnthalpy h_cool_inlet "Enthalpy of the coolant that flows in";
  SI.Temperature Tcool_inlet "Temperature of the coolant that flows in";
  SI.TemperatureDifference dT_cool "Wall temperature minus that of the coolant that flows in";
  SI.SpecificHeatCapacity cp_cool_in "Specific heat capacity of the coolant that flows in";
  SI.SpecificHeatCapacity cp_cool "Specific heat capacity midway between the coolant inlet and outlet";
  Real UA_m(unit="J/(kg.K)") "Conductance between the middle of the wall and the coolant, over the coolant flow";
  SI.Temperature Tcool_reach "Temperature that the coolant reaches, at most its boiling point";
  SI.Temperature Tcool_state "Mean coolant temperature, for the heat transfer coefficient";
  SI.Temperature Tcool_limit "Boiling point of the coolant if the wall is past it, else a temperature past that of the wall";
  SI.Temperature Tcool_first "Temperature of the coolant with the heat that takes liquid to the wall temperature";
  Real NTU_cool(unit="1") "Number of transfer units";
  Real r_cool(unit="1") "Smallest distance to the wall temperature over that at the inlet";
  SI.SpecificEnthalpy dh_cool_area "Enthalpy rise that the area of the tubes allows";
  SI.SpecificEnthalpy dh_cool "Enthalpy rise of the coolant on its way through the tubes";
equation
  assert(medium.p > 1000, "Condenser pressure is too low, check liquid level.");
  assert(level < 0.99*level_max, "Condenser is full of liquid, invalid condition.");
  mb = feed.m_flow + drain.m_flow;
  Ub = feed.m_flow*actualStream(feed.h_outflow) + drain.m_flow*actualStream(
    drain.h_outflow) + heatRes_outer.port_a.Q_flow;
  for i in 1:Medium.nXi loop
    mXib[i] = feed.m_flow*actualStream(feed.Xi_outflow[i]) + drain.m_flow*
      actualStream(drain.Xi_outflow[i]);
  end for;
  for i in 1:Medium.nC loop
    mCb[i] = feed.m_flow*actualStream(feed.C_outflow[i]) + drain.m_flow*
      actualStream(drain.C_outflow[i]);
  end for;
  // Hotwell below level zero, above it the shell: a segment of the circle if it lies
  V_liquid - V_hotwell = noEvent(if level <= 0 then A_hotwell*level else if DrumOrientation == 0 then length*(diameter^2/4*
    acos(max(-1, 1 - 2*level/diameter)) - (diameter/2 - level)*sqrt(max(0, level*(diameter - level)))) else pi*diameter^2/4*level);
  V_liquid =(1 - mediaProps.x_abs)*m/mediaProps.rho_lsat
                                                      "Liquid volume";
  // Boundary Conditions
  m_flow = feed.m_flow;
  feed.p = medium.p;
  feed.h_outflow = medium.h;
  feed.C_outflow = C;
  drain.p =medium.p + mediaProps.rho_lsat*g_n*(level + V_hotwell/A_hotwell);
  drain.h_outflow =TRANSFORM.Math.spliceTanh(
    medium.h,
    mediaProps.h_lsat,
    mediaProps.x_abs - 0.75,
    0.25);
  feed.Xi_outflow = medium.Xi;
  drain.Xi_outflow = medium.Xi;
  drain.C_outflow = C;
  /* Coolant Equations */
  // The wall has one temperature, so the log mean equation has a solution in closed form: the distance to the wall falls by
  // the factor exp(-NTU), without iteration for the outlet and also for a coolant that stands. If the coolant reaches its
  // boiling point on the way, the factor stays at the value it has there, r_cool, and the rest of the area works at that distance.
  h_cool_inlet = if feed_cool.m_flow >= 0 then inStream(feed_cool.h_outflow) else inStream(drain_cool.h_outflow);
  Tcool_inlet = CoolMedium.temperature(CoolMedium.setState_phX(feed_cool.p, h_cool_inlet, if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)));
  dT_cool = tubeWall.material.T - Tcool_inlet;
  cp_cool_in = CoolMedium.specificHeatCapacityCp(CoolMedium.setState_pTX(feed_cool.p, if CoolMedium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(feed_cool.p, Tcool_inlet, true) else Tcool_inlet, if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)));
  UA_m = 1/((heatRes_inner.R[1] + tubeWall.R/2)*noEvent(max(abs(feed_cool.m_flow), Modelica.Constants.eps)));
  Tcool_reach = CoolMedium.temperature(CoolMedium.setState_phX(feed_cool.p, h_cool_inlet + cp_cool_in*dT_cool*(1 - exp(-UA_m/cp_cool_in)), if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)));
  // The boiling point, if the wall is past it: first the heat that liquid needs to get to the wall temperature, then, from where that
  // leads, 1.2 times what is missing. Liquid gets past the wall temperature if its specific heat capacity rises by less than 20 % on the
  // way, and only by a little, so that a wall near a temperature limit of the medium is no trouble. Boiling coolant stays where it is.
  Tcool_first = CoolMedium.temperature(CoolMedium.setState_phX(feed_cool.p, h_cool_inlet + cp_cool_in*dT_cool, if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)));
  Tcool_limit = CoolMedium.temperature(CoolMedium.setState_phX(feed_cool.p, h_cool_inlet + cp_cool_in*(dT_cool + 1.2*noEvent(if dT_cool >= 0 then max(0,
    tubeWall.material.T - Tcool_first) else min(0, tubeWall.material.T - Tcool_first))), if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)));
  // Between inlet and outlet, so that it is never that of the vapor while the coolant is liquid
  cp_cool = CoolMedium.specificHeatCapacityCp(CoolMedium.setState_pTX(feed_cool.p, if CoolMedium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(feed_cool.p, (Tcool_inlet + Tcool_reach)/2, true) else (Tcool_inlet + Tcool_reach)/2, if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)));
  NTU_cool = UA_m/cp_cool;
  r_cool = noEvent(max(exp(-min(NTU_cool, 100)), if abs(dT_cool) > 1e-3 then (tubeWall.material.T - Tcool_limit)/dT_cool else 0));
  dh_cool_area = cp_cool*dT_cool*(1 - r_cool + (NTU_cool + log(r_cool))*r_cool);
  // Coolant that boils dry goes no further than to the wall temperature. Some media give no state within 1 K of the boiling point,
  // so the enthalpy is taken at least 1.05 K past it, which is little against the heat of evaporation.
  dh_cool = noEvent(if (tubeWall.material.T - Tcool_limit)*dT_cool <= 0 then dh_cool_area elseif dT_cool > 0 then min(dh_cool_area,
    CoolMedium.specificEnthalpy_pTX(feed_cool.p, if CoolMedium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(feed_cool.p, max(tubeWall.material.T, Tcool_limit + 1.05), true) else max(tubeWall.material.T, Tcool_limit + 1.05), if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)) - h_cool_inlet) else max(dh_cool_area,
    CoolMedium.specificEnthalpy_pTX(feed_cool.p, if CoolMedium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(feed_cool.p, min(tubeWall.material.T, Tcool_limit - 1.05), true) else min(tubeWall.material.T, Tcool_limit - 1.05), if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else inStream(drain_cool.Xi_outflow)) - h_cool_inlet));
  // For the heat transfer coefficient, where it chooses the phase only: that in which the coolant flows in. Midway to the outlet or before
  // it, which keeps it away from the boiling point. It stays there only for wet coolant, and the 0.01 K less, where the state is used, make
  // that liquid whatever the rounding (the functions of the steam tables agree to a few mK).
  Tcool_state = noEvent(if dT_cool >= 0 then min(tubeWall.material.T - dT_lm, (Tcool_inlet + Tcool_reach)/2) else max(tubeWall.material.T
     - dT_lm, (Tcool_inlet + Tcool_reach)/2));
  dT_lm = noEvent(if NTU_cool > 1e-4 then dh_cool/UA_m else dT_cool);
  state_coolingwater = CoolMedium.setState_phX(
    drain_cool.p,
    if feed_cool.m_flow >= 0 then drain_cool.h_outflow else inStream(drain_cool.h_outflow),
    if feed_cool.m_flow >= 0 then drain_cool.Xi_outflow else inStream(drain_cool.Xi_outflow));
  // Boundary Conditions
  feed_cool.p = drain_cool.p;
  Tcool_in = CoolMedium.temperature(CoolMedium.setState_phX(
    feed_cool.p,
    if feed_cool.m_flow >= 0 then inStream(feed_cool.h_outflow) else feed_cool.h_outflow,
    if feed_cool.m_flow >= 0 then inStream(feed_cool.Xi_outflow) else feed_cool.Xi_outflow));
  Tcool_out = CoolMedium.temperature(state_coolingwater);
  Q_cool = heatRes_inner.Q_flows[1];
  drain_cool.h_outflow = inStream(feed_cool.h_outflow) + dh_cool;
  feed_cool.h_outflow = inStream(drain_cool.h_outflow) + dh_cool;
  feed_cool.m_flow + drain_cool.m_flow = 0;
  drain_cool.Xi_outflow = inStream(feed_cool.Xi_outflow);
  feed_cool.Xi_outflow = inStream(drain_cool.Xi_outflow);
  drain_cool.C_outflow = inStream(feed_cool.C_outflow);
  feed_cool.C_outflow = inStream(drain_cool.C_outflow);
  connect(T_condenser.y, T_shell.T_ext)
    annotation (Line(points={{-59,10},{-50.5,10}}, color={0,0,127}));
  connect(T_shell.port, heatRes_outer.port_b) annotation (Line(
      points={{-40,10},{-32,10}},
      color={191,0,0},
      thickness=0.5));
  connect(T_cool.port, heatRes_inner.port_b[1]) annotation (Line(
      points={{40,10},{30,10}},
      color={191,0,0},
      thickness=0.5));
  connect(T_coolant.y, T_cool.T_ext)
    annotation (Line(points={{59,10},{50.5,10}}, color={0,0,127}));
  connect(tubeWall.port_a, heatRes_inner.port_a[1])
    annotation (Line(points={{10,10},{16,10}}, color={191,0,0}));
  connect(tubeWall.port_b, heatRes_outer.port_a)
    annotation (Line(points={{-10,10},{-18,10}}, color={191,0,0}));
  annotation (
    Icon(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}}), graphics={
        Text(
          extent={{-147,111},{153,71}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName))}),
    Documentation(info="<html>
<p>Condenser with a cylinder of built-in dimensions above a hotwell, kept for models that need them. For new models use <code>Condenser</code>, which takes a geometry model.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The state fills the whole vessel: the vapor above the liquid holds mass and energy. The volume of the tubes is not subtracted.</li>
<li>The coolant stores nothing and drives the heat transfer with its logarithmic mean temperature difference to the tube wall. It may flow in either direction. When it stands it takes up no heat.</li>
<li>Coolant that reaches its boiling point in the tubes boils at that temperature on the rest of the area, with the coefficient of single-phase flow (of liquid, if it flows in wet), which is too low for boiling. Once dry, it leaves at the wall temperature.</li>
<li>When the vessel holds more vapor than liquid by mass, the drain takes some of the vapor too: its enthalpy goes over from that of the liquid to the mean of the vessel. The run stops at a pressure below 1000 Pa. There is no message for an empty vessel.</li>
<li>The run stops when the level reaches 99 % of the height of the shell.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Set <code>alpha</code>, the heat transfer coefficient at the outside of the tubes: its default is only a placeholder.</li>
<li><code>level</code> and <code>level_start</code> count from the bottom of the cylinder and are negative while the liquid stays in the hotwell.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/Condenserold.html\">Condenser with coolant tubes</a> (web page).</p>
</html>"),
    Diagram(coordinateSystem(
        preserveAspectRatio=false,
        extent={{-100,-100},{100,100}})));
end Condenserold;
