within TRANSFORM.Fluid.Volumes;
model Condenser "Shell-and-tube condenser model with a liquid level"
  import TRANSFORM.Types.Dynamics;
  import Modelica.Constants.pi;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  extends BaseClasses.Icon_TwoVolume;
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
  parameter Boolean steamSpaceOutflow=false
    "= true to send vapor out of portSteamFeed, false the mixture"
    annotation (Dialog(tab="Advanced"));
  input SI.CoefficientOfHeatTransfer alphaInt_WExt=1
    "Heat transfer coefficient at the outside of the tubes"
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
  parameter SItf.ExtraProperty C_start_coolant[Medium_coolant.nC]=fill(0, Medium_coolant.nC)
    "Mass-specific value" annotation (Dialog(
      tab="Initialization",
      group="Coolant",
      enable=Medium_coolant.nC > 0));
  parameter Boolean exposeState_a_coolant = true "= true to expose state at portCoolant_a, false to add a resistance" annotation(Dialog(tab="Advanced",group="Inputs Coolant"),Evaluate=true);
  parameter Boolean exposeState_b_coolant = false "= true to expose state at portCoolant_b, false to add a resistance" annotation(Dialog(tab="Advanced",group="Inputs Coolant"),Evaluate=true);
  input SItf.HydraulicResistance R_a_coolant=1
    "Hydraulic resistance at portCoolant_a" annotation(Dialog(tab="Advanced",group="Inputs Coolant",enable=not exposeState_a_coolant));
  input SItf.HydraulicResistance R_b_coolant=1
    "Hydraulic resistance at portCoolant_b" annotation(Dialog(tab="Advanced",group="Inputs Coolant",enable= not exposeState_b_coolant));
  Interfaces.FluidPort_State portSteamFeed(redeclare package Medium = Medium) "Steam inlet port at the shell pressure"
    annotation (Placement(transformation(extent={{-80,60},{-60,80}}),
        iconTransformation(extent={{-80,60},{-60,80}})));
  Interfaces.FluidPort_Flow portCoolant_b(redeclare package Medium =
        Medium_coolant) "Coolant outlet port"
    annotation (Placement(transformation(extent={{100,-30},{120,-10}}),
        iconTransformation(extent={{100,-30},{120,-10}})));
  Interfaces.FluidPort_State portCoolant_a(
                                          redeclare package Medium =
        Medium_coolant) "Coolant inlet port"
    annotation (Placement(transformation(extent={{100,30},{120,50}}),
        iconTransformation(extent={{100,30},{120,50}})));
  Interfaces.FluidPort_State portFluidDrain(redeclare package Medium = Medium) "Condensate drain port at the shell bottom"
    annotation (Placement(transformation(extent={{-10,-88},{10,-68}}),
        iconTransformation(extent={{-10,-88},{10,-68}})));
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
    m_flows={portCoolant_a.m_flow/geometry.nTubes},
    dlengths={geometry.length_tube},
    surfaceAreas={geometry.surfaceAreaInt_WInt},
    states={volume_coolant.medium.state}) "Convection from the tubes to the coolant"
    annotation (Placement(transformation(extent={{13,0},{33,20}})));
  Media.BaseProperties2Phase mediaProps(redeclare package Medium = Medium,
      state=medium.state) "Two-phase properties of the shell fluid"
    annotation (Placement(transformation(extent={{-100,-100},{-80,-80}})));
  MixingVolume volume_coolant(
    use_HeatPort=true,
    nPorts_a=1,
    nPorts_b=1,
    redeclare package Medium = Medium_coolant,
    p_start=p_start_coolant,
    T_start=T_start_coolant,
    X_start=X_start_coolant,
    C_start=C_start_coolant,
    // For a tool that takes the mass and energy as states
    m(start=geometry.nTubes*pi*geometry.r_tube_inner^2*geometry.length_tube*Medium_coolant.density_pTX(p_start_coolant, T_start_coolant,
          X_start_coolant)),
    U(start=geometry.nTubes*pi*geometry.r_tube_inner^2*geometry.length_tube*Medium_coolant.density_pTX(p_start_coolant, T_start_coolant,
          X_start_coolant)*Medium_coolant.specificInternalEnergy(Medium_coolant.setState_pTX(p_start_coolant, T_start_coolant, X_start_coolant))),
    redeclare model Geometry =
        ClosureRelations.Geometry.Models.LumpedVolume.Cylinder (length=geometry.length_tube,
          crossArea=geometry.nTubes*pi*geometry.r_tube_inner^2),
    energyDynamics=energyDynamics) "Coolant in the tubes"
                             annotation (Placement(transformation(
        extent={{10,10},{-10,-10}},
        rotation=90,
        origin={60,10})));
  FittingsAndResistances.SpecifiedResistance resistance_a(redeclare package Medium =
               Medium_coolant, R=R_a_coolant) if not exposeState_a_coolant "Flow resistance at portCoolant_a"
                                    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={60,30})));
  FittingsAndResistances.SpecifiedResistance resistance_b(redeclare package Medium =
               Medium_coolant, R=R_b_coolant) if not exposeState_b_coolant "Flow resistance at portCoolant_b"
                                    annotation (Placement(transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={60,-10})));
equation
  assert(not use_VaporMass or geometry.V_vapor > -1e-6*geometry.V or geometry.V <= geometry.V_displaced, "No space is left for the vapor: the liquid and the parts inside, such as tubes, together fill the vessel.");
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
  // Total liquid volume
  if use_VaporMass then
    V = (1 - mediaProps.x_abs)*m/mediaProps.rho_lsat;
  else
    // The same as the equation above: with m = V*medium.d the amount cancels out of it.
    // Written this way, a tool that is given the pressure does not look for m in it.
    medium.d = mediaProps.rho_lsat;
  end if;
  // Boundary Conditions
  portSteamFeed.p = medium.p;
  // steamSpaceOutflow (opt-in): reverse flow out of the steam
  // port leaves from the STEAM SPACE: saturated vapour
  // while any liquid is present, the bulk state once superheated (x_abs -> 1). The bulk
  // mixture h (mostly liquid in a condenser) used to be handed to whatever drew from
  // this port, which filled a dead turbine train with liquid enthalpy after a trip.
  // Inflow (the design case) is unaffected.
  // Known limit: a shell whose bulk state is SUBCOOLED (x_abs clamps to 0) also delivers
  // h_vsat. That is deliberate — a condenser's hotwell is subcooled by its cooling water
  // while its steam space persists (x_th ~ -1e-4 at design), so x_abs = 0 cannot be read
  // as "no steam space" here; a draw from a genuinely liquid-full vessel is then
  // energy-conserving but unphysical (a refinement on x_th was tried and brought the
  // liquid enthalpy back).
  portSteamFeed.h_outflow = if steamSpaceOutflow then TRANSFORM.Math.spliceTanh(
    medium.h,
    mediaProps.h_vsat,
    mediaProps.x_abs - 0.95,
    0.05) else medium.h;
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
  connect(T_condenser.y, T_shell.T_ext)
    annotation (Line(points={{-59,10},{-50.5,10}}, color={0,0,127}));
  connect(T_shell.port, heatRes_outer.port_b) annotation (Line(
      points={{-40,10},{-32,10}},
      color={191,0,0},
      thickness=0.5));
  connect(tubeWall.port_a, heatRes_inner.port_a[1])
    annotation (Line(points={{10,10},{16,10}}, color={191,0,0}));
  connect(tubeWall.port_b, heatRes_outer.port_a)
    annotation (Line(points={{-10,10},{-18,10}}, color={191,0,0}));
  connect(heatRes_inner.port_b[1], volume_coolant.heatPort)
    annotation (Line(points={{30,10},{42,10},{54,10}}, color={191,0,0}));
  if exposeState_a_coolant then
    connect(volume_coolant.port_a[1],portCoolant_a);
  else
    connect(volume_coolant.port_a[1], resistance_a.port_b);
    connect(resistance_a.port_a, portCoolant_a);
  end if;
  if exposeState_b_coolant then
    connect(volume_coolant.port_b[1],portCoolant_b);
  else
    connect(volume_coolant.port_b[1], resistance_b.port_a);
    connect(resistance_b.port_b, portCoolant_b);
  end if;
  annotation (
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={
        Line(
          points={{100,40},{-59.1953,40},{-64,40},{-68,36},{-70,30},{-68,24},{-64,
              20},{-60,20},{58,20},{64,20},{68,16},{70,10},{68,4},{64,0},{58,0},
              {-58,0},{-64,0},{-68,-4},{-70,-10},{-68,-16},{-64,-20},{-58,-20},{
              100,-20}},
          color={0,0,0},
          smooth=Smooth.Bezier),
        Polygon(
          points={{10,40},{16,38},{20,36},{20,34},{22,36},{26,38},{32,38},{34,38},
              {36,40},{10,40}},
          lineColor={0,0,0},
          smooth=Smooth.Bezier,
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{22,32},{20,28}},
          lineColor={0,0,0},
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-60,20},{-54,18},{-50,16},{-50,14},{-48,16},{-44,18},{-38,18},
              {-36,18},{-34,20},{-60,20}},
          lineColor={0,0,0},
          smooth=Smooth.Bezier,
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-48,12},{-50,8}},
          lineColor={0,0,0},
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{4,0},{10,-2},{14,-4},{14,-6},{16,-4},{20,-2},{26,-2},{28,-2},
              {30,0},{4,0}},
          lineColor={0,0,0},
          smooth=Smooth.Bezier,
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{14,-8},{12,-12}},
          lineColor={0,0,0},
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Polygon(
          points={{-66,-20},{-60,-22},{-56,-24},{-56,-26},{-54,-24},{-50,-22},{-44,
              -22},{-42,-22},{-40,-20},{-66,-20}},
          lineColor={0,0,0},
          smooth=Smooth.Bezier,
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{-56,-28},{-58,-32}},
          lineColor={0,0,0},
          fillColor={85,170,255},
          fillPattern=FillPattern.Solid)}),
    Documentation(info="<html>
<p>Shell-and-tube condenser with a liquid level: steam that enters at <code>portSteamFeed</code> condenses on tubes with coolant inside and leaves as liquid at <code>portFluidDrain</code>. The pressure follows from the heat that the coolant takes out; <code>IdealCondenser</code> fixes the pressure and has no coolant.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The vapor above the liquid holds no mass or energy unless <code>use_VaporMass=true</code>. Without it, steady states are right, but with little liquid the pressure changes too fast.</li>
<li>With <code>use_VaporMass=true</code> the tubes are taken as above the liquid: their volume is not filled with vapor. The level does not depend on them.</li>
<li>The coolant in the tubes is one mixed volume: its outlet temperature drives the heat transfer, not a log mean temperature difference. This gives too little heat transfer, and so too high a pressure, when the coolant warms up much. <code>Condenser2</code> is closer in a steady state.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Always set <code>alphaInt_WExt</code>. No correlation computes it, and its default is only a placeholder that lets almost nothing condense.</li>
<li>Set <code>steamSpaceOutflow=true</code> if the flow at <code>portSteamFeed</code> can reverse, as after a turbine trip. Otherwise the fluid drawn there has the mean enthalpy of the vessel, close to that of the liquid.</li>
<li>Give the coolant outlet a realistic flow resistance, with <code>R_b_coolant</code> or in the pipe that follows. The default is next to none: the coolant pressure then follows every change at once, and OpenModelica can take thousands of extra steps.</li>
<li><code>BaseClasses.PartialVolume_wlevel</code> says what the start options fix.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Volumes/Condenser.html\">Condenser with coolant tubes</a> (web page).</p>
</html>"),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}})));
end Condenser;
