within TRANSFORM.Fluid.Volumes;
model Condenser2 "Condenser model with a log mean coolant temperature"
  import TRANSFORM.Types.Dynamics;
  import Modelica.Constants.pi;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.Cylinder_wInternalPipe
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.TwoVolume_withLevel.withInternals.PartialInternal
    "Shape and dimensions" annotation (Dialog(group="Geometry"), choicesAllMatching=true);
  Geometry geometry(V_liquid=V, level_start=level_start) "Shape and dimensions"
    annotation (Placement(transformation(extent={{-78,82},{-62,98}})));
  extends TRANSFORM.Fluid.Volumes.BaseClasses.PartialVolume_wlevel(
    redeclare replaceable package Medium =
        Modelica.Media.Water.StandardWater
      constrainedby Modelica.Media.Interfaces.PartialTwoPhaseMedium,
    final level=geometry.level,
    final saturatedLiquid=not use_VaporMass,
    V_total=geometry.V - geometry.V_internals,
    m(start=geometry.V_liquid_start*Medium.bubbleDensity(Medium.setSat_p(p_start)) + (if use_VaporMass then geometry.V_vapor_start*
          Medium.dewDensity(Medium.setSat_p(p_start)) else 0)),
    U(start=geometry.V_liquid_start*(Medium.bubbleDensity(Medium.setSat_p(p_start))*Medium.bubbleEnthalpy(Medium.setSat_p(p_start)) - p_start)
           + (if use_VaporMass then geometry.V_vapor_start*(Medium.dewDensity(Medium.setSat_p(p_start))*Medium.dewEnthalpy(
          Medium.setSat_p(p_start)) - p_start) else 0)),
    level_start=geometry.level_0,
    T_start=Medium.saturationTemperature(p_start),
    h_start=if use_VaporMass then (geometry.V_liquid_start*Medium.bubbleDensity(Medium.setSat_p(p_start))*Medium.bubbleEnthalpy(
        Medium.setSat_p(p_start)) + geometry.V_vapor_start*Medium.dewDensity(Medium.setSat_p(p_start))*Medium.dewEnthalpy(
        Medium.setSat_p(p_start)))/(geometry.V_liquid_start*Medium.bubbleDensity(Medium.setSat_p(p_start)) + geometry.V_vapor_start*
        Medium.dewDensity(Medium.setSat_p(p_start))) else Medium.bubbleEnthalpy(Medium.setSat_p(p_start)),
    medium(phase(start=if (h_start < Medium.bubbleEnthalpy(Medium.setSat_p(
            p_start)) or h_start > Medium.dewEnthalpy(Medium.setSat_p(p_start))
             or p_start > Medium.fluidConstants[1].criticalPressure) then 1
             else 2)));
  parameter Dynamics energyDynamicsWall=Dynamics.DynamicFreeInitial
    "Formulation of tube wall energy balance"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  replaceable package Medium_coolant = Modelica.Media.Water.StandardWater
    constrainedby Modelica.Media.Interfaces.PartialMedium "Cooling medium"
    annotation (choicesAllMatching);
  replaceable package MaterialWall =
      TRANSFORM.Media.Solids.CustomSolids.Lambda_fT_d_7763_cp_fT constrainedby TRANSFORM.Media.Interfaces.Solids.PartialAlloy
                                            "Coolant wall material properties"
    annotation (choicesAllMatching=true);
  input SI.CoefficientOfHeatTransfer alphaInt_WExt=1
    "Heat transfer coefficient at the outside of the tubes"
    annotation (Dialog(group="Inputs Heat Transfer"));
  input SI.CoefficientOfHeatTransfer alphaInt_WInt=16912
    "Deprecated: not used, removed in 2.0.0"
    annotation (Dialog(group="Inputs Heat Transfer"));
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  parameter SI.Temperature T_start_wall=293.15
    "Tube wall temperature start value"
    annotation (Dialog(tab="Initialization"));
  parameter SI.Pressure p_start_coolant = 2e5 "Coolant start pressure" annotation(Dialog(tab="Initialization",group="Coolant"));
  parameter SI.Temperature T_start_coolant=T_start_wall - 5
    "Coolant start temperature"
    annotation (Dialog(tab="Initialization", group="Coolant"));
  parameter SI.MassFraction X_start_coolant[Medium_coolant.nX] = Medium_coolant.X_default "Coolant start mass fractions" annotation(Dialog(tab="Initialization",group="Coolant"));
  Medium_coolant.ThermodynamicState state_coolant "Coolant state at portCoolant_b";
  SI.Power Q_cool "Heat flow rate to the coolant";
  SI.MassFlowRate m_flow "Steam mass flow rate into the shell";
  SI.Temperature Tcool_in "Cooling water inlet temperature";
  SI.Temperature Tcool_out "Cooling water outlet temperature";
  Modelica.Units.NonSI.Temperature_degC dT_lm
    "Log mean temperature difference, water side";
  Interfaces.FluidPort_State portSteamFeed(redeclare package Medium = Medium) "Steam inlet port at the shell pressure"
    annotation (Placement(transformation(extent={{-80,60},{-60,80}}),
        iconTransformation(extent={{-80,60},{-60,80}})));
  Interfaces.FluidPort_Flow portCoolant_b(redeclare package Medium =
        Medium_coolant, h_outflow(start=
          Medium_coolant.specificEnthalpy(Medium_coolant.setState_pTX(
          p_start_coolant,
          if Medium_coolant.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p_start_coolant, T_start_coolant, true) else T_start_coolant,
          X_start_coolant)))) "Coolant outlet port"
    annotation (Placement(transformation(extent={{100,-30},{120,-10}}),
        iconTransformation(extent={{100,-30},{120,-10}})));
  Interfaces.FluidPort_Flow portCoolant_a(redeclare package Medium =
        Medium_coolant) "Coolant inlet port"
    annotation (Placement(transformation(extent={{100,30},{120,50}}),
        iconTransformation(extent={{100,30},{120,50}})));
  Interfaces.FluidPort_State portFluidDrain(redeclare package Medium = Medium) "Condensate drain port at the shell bottom"
    annotation (Placement(transformation(extent={{-10,-110},{10,-90}}),
        iconTransformation(extent={{-10,-110},{10,-90}})));
  TRANSFORM.HeatAndMassTransfer.Volumes.SimpleWall tubeWall(
    T_start=T_start_wall,
    th=geometry.th_tube,
    surfaceArea=(geometry.surfaceAreaInt_WInt + geometry.surfaceAreaInt_WExt)/2,
    energyDynamics=energyDynamicsWall,
    redeclare package Material = MaterialWall) "Tube wall" annotation (Placement(
        transformation(
        origin={0,10},
        extent={{-10,10},{10,-10}},
        rotation=180)));
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_cool(use_port=true) "Mean coolant temperature for the tube heat transfer"
    annotation (Placement(transformation(extent={{55,2.5},{40,17.5}})));
  Modelica.Blocks.Sources.RealExpression T_coolant(y=tubeWall.material.T -
        dT_lm) "Wall temperature minus the log mean difference" annotation (Placement(transformation(extent={{80,0},{60,20}})));
  HeatAndMassTransfer.Resistances.Heat.Convection heatRes_outer(surfaceArea=
        geometry.surfaceAreaInt_WExt, alpha=alphaInt_WExt) "Convection from the shell fluid to the tubes" annotation (
      Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=180,
        origin={-25,10})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Temperature T_shell(use_port=
       true) "Shell fluid temperature for the tube heat transfer"
    annotation (Placement(transformation(extent={{-55,2.5},{-40,17.5}})));
  Modelica.Blocks.Sources.RealExpression T_condenser(y=medium.T) "Shell fluid temperature"
    annotation (Placement(transformation(extent={{-80,0},{-60,20}})));
  HeatAndMassTransfer.Resistances.Heat.ConvectionMedia heatRes_inner(
    dimensions={geometry.r_tube_inner*2},
    redeclare model HeatTransferCoeff =
        HeatAndMassTransfer.ClosureRelations.HeatTransfer.Models.Nus_SinglePhase_2Region,
    redeclare package Medium = Medium_coolant,
    states={if Medium_coolant.mediumName == "R134a_ph" then coolantState(portCoolant_a.p, Tcool_state - 0.01, actualStream(portCoolant_b.Xi_outflow)) else Medium_coolant.setState_pTX(portCoolant_a.p,
        Tcool_state - 0.01, actualStream(portCoolant_b.Xi_outflow))},
    m_flows={portCoolant_a.m_flow/geometry.nTubes},
    dlengths={geometry.length_tube},
    surfaceAreas={geometry.surfaceAreaInt_WInt}) "Convection from the tubes to the coolant"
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
    output Medium_coolant.ThermodynamicState state "State";
  algorithm
    state := Medium_coolant.setState_pTX(p, if Medium_coolant.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(p, T, true) else T, X);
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
  mb =portSteamFeed.m_flow + portFluidDrain.m_flow;
  Ub =portSteamFeed.m_flow*actualStream(portSteamFeed.h_outflow) +
    portFluidDrain.m_flow*actualStream(portFluidDrain.h_outflow) +
    heatRes_outer.port_a.Q_flow;
  for i in 1:Medium.nXi loop
    mXib[i] =portSteamFeed.m_flow*actualStream(portSteamFeed.Xi_outflow[i]) +
      portFluidDrain.m_flow*actualStream(portFluidDrain.Xi_outflow[i]);
  end for;
  for i in 1:Medium.nC loop
    mCb[i] =portSteamFeed.m_flow*actualStream(portSteamFeed.C_outflow[i]) +
      portFluidDrain.m_flow*actualStream(portFluidDrain.C_outflow[i]);
  end for;
  if use_VaporMass then
    V = (1 - mediaProps.x_abs)*m/mediaProps.rho_lsat;
  else
    // The same as the equation above: with m = V*medium.d the amount cancels out of it.
    // Written this way, a tool that is given the pressure does not look for m in it.
    medium.d = mediaProps.rho_lsat;
  end if;
  // Boundary Conditions
  m_flow =portSteamFeed.m_flow;
  portSteamFeed.p = medium.p;
  portSteamFeed.h_outflow = medium.h;
  portSteamFeed.C_outflow = C;
  portFluidDrain.p = medium.p + mediaProps.rho_lsat*g_n*level;
  portFluidDrain.h_outflow = TRANSFORM.Math.spliceTanh(
    medium.h,
    mediaProps.h_lsat,
    mediaProps.x_abs - 0.75,
    0.25);
  portSteamFeed.Xi_outflow = medium.Xi;
  portFluidDrain.Xi_outflow = medium.Xi;
  portFluidDrain.C_outflow = C;
  /* Coolant Equations */
  // The wall has one temperature, so the log mean equation has a solution in closed form: the distance to the wall falls by
  // the factor exp(-NTU), without iteration for the outlet and also for a coolant that stands. If the coolant reaches its
  // boiling point on the way, the factor stays at the value it has there, r_cool, and the rest of the area works at that distance.
  h_cool_inlet = if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.h_outflow) else inStream(portCoolant_b.h_outflow);
  Tcool_inlet = Medium_coolant.temperature(Medium_coolant.setState_phX(portCoolant_a.p, h_cool_inlet, if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)));
  dT_cool = tubeWall.material.T - Tcool_inlet;
  cp_cool_in = Medium_coolant.specificHeatCapacityCp(Medium_coolant.setState_pTX(portCoolant_a.p, if Medium_coolant.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(portCoolant_a.p, Tcool_inlet, true) else Tcool_inlet, if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)));
  UA_m = 1/((heatRes_inner.R[1] + tubeWall.R/2)*noEvent(max(abs(portCoolant_a.m_flow), Modelica.Constants.eps)));
  Tcool_reach = Medium_coolant.temperature(Medium_coolant.setState_phX(portCoolant_a.p, h_cool_inlet + cp_cool_in*dT_cool*(1 - exp(-UA_m/cp_cool_in)), if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)));
  // The boiling point, if the wall is past it: first the heat that liquid needs to get to the wall temperature, then, from where that
  // leads, 1.2 times what is missing. Liquid gets past the wall temperature if its specific heat capacity rises by less than 20 % on the
  // way, and only by a little, so that a wall near a temperature limit of the medium is no trouble. Boiling coolant stays where it is.
  Tcool_first = Medium_coolant.temperature(Medium_coolant.setState_phX(portCoolant_a.p, h_cool_inlet + cp_cool_in*dT_cool, if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)));
  Tcool_limit = Medium_coolant.temperature(Medium_coolant.setState_phX(portCoolant_a.p, h_cool_inlet + cp_cool_in*(dT_cool + 1.2*noEvent(if dT_cool >= 0 then max(0,
    tubeWall.material.T - Tcool_first) else min(0, tubeWall.material.T - Tcool_first))), if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)));
  // Between inlet and outlet, so that it is never that of the vapor while the coolant is liquid
  cp_cool = Medium_coolant.specificHeatCapacityCp(Medium_coolant.setState_pTX(portCoolant_a.p, if Medium_coolant.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(portCoolant_a.p, (Tcool_inlet + Tcool_reach)/2, true) else (Tcool_inlet + Tcool_reach)/2, if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)));
  NTU_cool = UA_m/cp_cool;
  r_cool = noEvent(max(exp(-min(NTU_cool, 100)), if abs(dT_cool) > 1e-3 then (tubeWall.material.T - Tcool_limit)/dT_cool else 0));
  dh_cool_area = cp_cool*dT_cool*(1 - r_cool + (NTU_cool + log(r_cool))*r_cool);
  // Coolant that boils dry goes no further than to the wall temperature. Some media give no state within 1 K of the boiling point,
  // so the enthalpy is taken at least 1.05 K past it, which is little against the heat of evaporation.
  dh_cool = noEvent(if (tubeWall.material.T - Tcool_limit)*dT_cool <= 0 then dh_cool_area elseif dT_cool > 0 then min(dh_cool_area,
    Medium_coolant.specificEnthalpy_pTX(portCoolant_a.p, if Medium_coolant.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(portCoolant_a.p, max(tubeWall.material.T, Tcool_limit + 1.05), true) else max(tubeWall.material.T, Tcool_limit + 1.05), if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)) - h_cool_inlet) else max(dh_cool_area,
    Medium_coolant.specificEnthalpy_pTX(portCoolant_a.p, if Medium_coolant.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(portCoolant_a.p, min(tubeWall.material.T, Tcool_limit - 1.05), true) else min(tubeWall.material.T, Tcool_limit - 1.05), if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else inStream(portCoolant_b.Xi_outflow)) - h_cool_inlet));
  // For the heat transfer coefficient, where it chooses the phase only: that in which the coolant flows in. Midway to the outlet or before
  // it, which keeps it away from the boiling point. It stays there only for wet coolant, and the 0.01 K less, where the state is used, make
  // that liquid whatever the rounding (the functions of the steam tables agree to a few mK).
  Tcool_state = noEvent(if dT_cool >= 0 then min(tubeWall.material.T - dT_lm, (Tcool_inlet + Tcool_reach)/2) else max(tubeWall.material.T
     - dT_lm, (Tcool_inlet + Tcool_reach)/2));
  dT_lm = noEvent(if NTU_cool > 1e-4 then dh_cool/UA_m else dT_cool);
  state_coolant = Medium_coolant.setState_phX(
    portCoolant_b.p,
    if portCoolant_a.m_flow >= 0 then portCoolant_b.h_outflow else inStream(portCoolant_b.h_outflow),
    if portCoolant_a.m_flow >= 0 then portCoolant_b.Xi_outflow else inStream(portCoolant_b.Xi_outflow));
  // Boundary Conditions
  portCoolant_a.p = portCoolant_b.p;
  Tcool_in = Medium_coolant.temperature(Medium_coolant.setState_phX(
    portCoolant_a.p,
    if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.h_outflow) else portCoolant_a.h_outflow,
    if portCoolant_a.m_flow >= 0 then inStream(portCoolant_a.Xi_outflow) else portCoolant_a.Xi_outflow));
  Tcool_out =Medium_coolant.temperature(state_coolant);
  Q_cool = heatRes_inner.Q_flows[1];
  portCoolant_b.h_outflow = inStream(portCoolant_a.h_outflow) + dh_cool;
  portCoolant_a.h_outflow = inStream(portCoolant_b.h_outflow) + dh_cool;
  portCoolant_a.m_flow + portCoolant_b.m_flow = 0;
  portCoolant_b.Xi_outflow = inStream(portCoolant_a.Xi_outflow);
  portCoolant_a.Xi_outflow = inStream(portCoolant_b.Xi_outflow);
  portCoolant_b.C_outflow = inStream(portCoolant_a.C_outflow);
  portCoolant_a.C_outflow = inStream(portCoolant_b.C_outflow);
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
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={Text(
          extent={{-147,111},{153,71}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true, showName))}),
    Documentation(info="<html>
<p><code>Condenser</code> with the coolant side as a log mean temperature difference between the tube wall and the coolant, and no mass or energy stored in the coolant. The start options are those of <code>BaseClasses.PartialVolume_wlevel</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The vapor above the liquid holds no mass or energy unless <code>use_VaporMass=true</code>, as in <code>Condenser</code>.</li>
<li>The coolant may flow in either direction. When it stands it takes up no heat.</li>
<li>Coolant that reaches its boiling point in the tubes boils at that temperature on the rest of the area, with the coefficient of single-phase flow (of liquid, if it flows in wet), which is too low for boiling. Once dry, it leaves at the wall temperature.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Always set <code>alphaInt_WExt</code>, as in <code>Condenser</code>.</li>
<li>The coefficient inside the tubes comes from a correlation for single-phase flow.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/Condenser2.html\">Condenser with coolant tubes</a> (web page).</p>
</html>"),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}})));
end Condenser2;
