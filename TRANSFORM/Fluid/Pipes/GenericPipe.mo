within TRANSFORM.Fluid.Pipes;
model GenericPipe "Superseded pipe model with one heat transfer surface"
  extends TRANSFORM.Icons.ObsoleteModel;
  import TRANSFORM.Math.linspace_1D;
  import TRANSFORM.Math.linspaceRepeat_1D;
  import TRANSFORM.Fluid.Types.LumpedLocation;
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM;
  import Modelica.Fluid.Types.ModelStructure;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  BaseClasses.Summary summary(
    T_effective=sum(mediums.T .* ms/sum(ms)),
    T_max=max(mediums.T),
    xpos_norm=summary.xpos/sum(geometry.dlengths),
    xpos={if i == 1 and exposeState_a then 0 elseif i == nV and exposeState_b then sum(geometry.dlengths)
         else sum({(if j < i then 1 elseif j == i then 0.5 else 0)*geometry.dlengths[j] for j in 1:nV}) for i in 1:nV}) "Convenience quantities for analysis and visualization"
    annotation (Placement(transformation(extent={{80,-100},{100,-80}})));
  parameter Boolean allowFlowReversal = true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation(Dialog(tab="Advanced"), Evaluate=true);
  Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium,m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0)) "Fluid port a (design inlet)" annotation (Placement(
        transformation(extent={{-110,-10},{-90,10}}), iconTransformation(extent={{-110,-10},{-90,
            10}})));
  Interfaces.FluidPort_Flow    port_b(redeclare package Medium = Medium,m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0)) "Fluid port b (design outlet)" annotation (
      Placement(transformation(extent={{90,-10},{110,10}}), iconTransformation(extent={{90,-10},
            {110,10}})));
  parameter Real nParallel=1 "# of parallel components";
  //extends TRANSFORM.Fluid.Pipes.ClosureModels.Geometry.PipeIcons(final figure=geometry.figure);
  extends BaseClasses.PartialDistributedVolume(
    final ds_slip=flowModel.ds_slip,
    final us_slip=flowModel.us_slip,
    final Vs=geometry.Vs,
    final nV= geometry.nV,
    ps_start=linspace_1D(
        p_a_start,
        p_b_start,nV),
    Ts_start=linspace_1D(
        T_a_start,
        T_b_start,nV),
    hs_start=if not use_Ts_start then linspace_1D(
        h_a_start,
        h_b_start,nV)
             else {Medium.specificEnthalpy_pTX(
        ps_start[i],
        Ts_start[i],
        Xs_start[i, 1:Medium.nX]) for i in 1:nV},
    Xs_start=linspaceRepeat_1D(
        X_a_start,
        X_b_start,nV),
    Cs_start=linspaceRepeat_1D(
        C_a_start,
        C_b_start,nV));
  /* Initialization Tab*/
  parameter SI.AbsolutePressure p_a_start = Medium.p_default "Pressure at port a"
    annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_b_start=p_a_start + (if m_flow_a_start > 0 then -1e3 elseif m_flow_a_start < 0 then 1e3 else 0)  "Pressure at port b"
    annotation (Dialog(tab="Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.Temperature T_a_start=Medium.T_default "Temperature at port a" annotation (
      Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start));
  parameter SI.Temperature T_b_start=T_a_start "Temperature at port b" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start));
  parameter SI.SpecificEnthalpy h_a_start=Medium.specificEnthalpy_pTX(
      p_a_start,
      T_a_start,
      X_a_start) "Specific enthalpy at port a" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start));
  parameter SI.SpecificEnthalpy h_b_start=Medium.specificEnthalpy_pTX(
      p_b_start,
      T_b_start,
      X_b_start) "Specific enthalpy at port b" annotation (Dialog(
      tab="Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start));
  parameter SI.MassFraction X_a_start[Medium.nX]=Medium.X_default
    "Mass fraction at port a"
    annotation (Dialog(tab="Initialization", group="Start Value: Species Mass Fraction"));
  parameter SI.MassFraction X_b_start[Medium.nX]=X_a_start
    "Mass fraction at port b"
    annotation (Dialog(tab="Initialization", group="Start Value: Species Mass Fraction"));
  parameter SItf.ExtraProperty C_a_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-specific value at port a"
    annotation (Dialog(tab="Initialization", group="Start Value: Trace Substances"));
  parameter SItf.ExtraProperty C_b_start[Medium.nC]=C_a_start
    "Mass-specific value at port b"
    annotation (Dialog(tab="Initialization", group="Start Value: Trace Substances"));
  parameter SI.MassFlowRate m_flow_a_start = 0 "Mass flow rate at port_a"
    annotation (Dialog(tab="Initialization", group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_b_start=-m_flow_a_start "Mass flow rate at port_b"
    annotation (Dialog(tab="Initialization", group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate[nV + 1] m_flows_start=linspace(
      m_flow_a_start,
      -m_flow_b_start,
      nV + 1) "Mass flow rates" annotation (Dialog(tab="Initialization", group=
         "Start Value: Mass Flow Rate"));
  // Geometry Model
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe
                                                                          "Shape and dimensions"
    annotation (Dialog(group="Geometry"),choicesAllMatching=true);
  Geometry geometry "Shape and dimensions" annotation (Placement(transformation(extent={{-78,82},{-62,98}})));
  // Flow Model
   replaceable model FlowModel =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
                                                      constrainedby
    TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.PartialDistributedStaggeredFlow
                                                 "Flow models (i.e., momentum, pressure loss, wall friction)" annotation (Dialog(
         group="Pressure Loss"), choicesAllMatching=true);
   FlowModel flowModel(
     redeclare final package Medium = Medium,
     final nFM=nFM,
     final momentumDynamics=momentumDynamics,
     final dimensions=dimensionsFM,
     final crossAreas=crossAreasFM,
     final perimeters=perimetersFM,
     final dlengths=dlengthsFM,
     final roughnesses=roughnessesFM,
     final dheights=dheightsFM,
     final states=statesFM,
     final vs=vsFM,
     final ds_flux=dsFM_flux,
     final nHeld=if use_slipMass then nV else 0,
     final ps_held={mediums[i].p for i in 1:(if use_slipMass then nV else 0)},
     final hs_held={mediums[i].h for i in 1:(if use_slipMass then nV else 0)},
     final ds_held={mediums[i].d for i in 1:(if use_slipMass then nV else 0)},
     final dps_start=dps_start,
     final m_flows_start=m_flowsFM_start,
     final g_n=g_n,
     final Ts_wall = Ts_wallFM,
     final allowFlowReversal=allowFlowReversal) "Pressure loss and momentum balance"
     annotation (Placement(transformation(extent={{-58,82},{-42,98}}, rotation=0)));
  // Heat Transfer Model
    parameter Boolean use_HeatTransfer=false "= true to use the HeatTransfer model"
      annotation (Dialog(group="Heat Transfer"));
    replaceable model HeatTransfer =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D.Ideal
      constrainedby TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D.PartialHeatTransfer_setT
      "Heat transfer between fluid and wall" annotation (Dialog(group="Heat Transfer", enable=
            use_HeatTransfer), choicesAllMatching=true);
    HeatTransfer heatTransfer(
      final nParallel=nParallel,
      redeclare package Medium = Medium,
      final nHT=nV,
      final states=mediums.state,
      final vs=vs,
      final dlengths=geometry.dlengths,
      final roughnesses=geometry.roughnesses,
      final surfaceAreas=geometry.surfaceAreas_nVtotal,
      final crossAreas=geometry.crossAreas,
      final dimensions=geometry.dimensions,
      final Ts_start=Ts_start) "Heat transfer between fluid and wall" annotation (Placement(transformation(
          extent={{-8,-8},{8,8}},
          rotation=0,
          origin={-20,60})));
  // Internal Heat Generation Model
  replaceable model InternalHeatGen =
      TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration
                                                     constrainedby
    TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.PartialInternalHeatGeneration
                                                "Internal heat generation" annotation (Dialog(
        group="Heat Transfer"), choicesAllMatching=true);
  InternalHeatGen internalHeatGen(
    redeclare final package Medium = Medium,
    final nV=nV,
    final Vs=geometry.Vs*nParallel,
    final dimensions=geometry.dimensions,
    final crossAreas=geometry.crossAreas*nParallel,
    final dlengths=geometry.dlengths,
    final states=mediums.state) "Internal heat generation"
    annotation (Placement(transformation(extent={{-38,82},{-22,98}}, rotation=0)));
  // Trace Mass Transfer Model
  parameter Boolean use_TraceMassTransfer=false "= true to use the TraceMassTransfer model"
    annotation (Dialog(group="Trace Mass Transfer"));
  replaceable model TraceMassTransfer =
      TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D.Ideal
    constrainedby TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D.PartialMassTransfer_setC
    "Trace substance mass transfer" annotation (Dialog(group="Trace Mass Transfer", enable=
          use_TraceMassTransfer), choicesAllMatching=true);
  TraceMassTransfer traceMassTransfer(
    final nParallel=nParallel,
    redeclare package Medium = Medium,
    nMT=nV,
    states=mediums.state,
    vs=vs,
    dlengths=geometry.dlengths,
    roughnesses=geometry.roughnesses,
    surfaceAreas=geometry.surfaceAreas_nVtotal,
    crossAreas=geometry.crossAreas,
    dimensions=geometry.dimensions,
    CsM_start=Cs_start,
    CsM_fluid=Cs,
    Ts_wall=Ts_wall) "Trace substance mass transfer" annotation (Placement(transformation(
        extent={{-8,-8},{8,8}},
        rotation=0,
        origin={-60,60})));
  // Internal Trace Substance Generation Model
  replaceable model InternalTraceGen =
      TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.GenericTraceGeneration
                                                     constrainedby
    TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.PartialInternalTraceGeneration
                                                "Internal trace substance generation" annotation (Dialog(
        group="Trace Mass Transfer"), choicesAllMatching=true);
  InternalTraceGen internalTraceGen(
    redeclare final package Medium = Medium,
    final nV=nV,
    final Cs = Cs,
    final Vs=geometry.Vs*nParallel,
    final dimensions=geometry.dimensions,
    final crossAreas=geometry.crossAreas*nParallel,
    final dlengths=geometry.dlengths,
    final states=mediums.state) "Internal trace substance generation"
    annotation (Placement(transformation(extent={{-18,82},{-2,98}},  rotation=0)));
  // Assumptions
  parameter Boolean exposeState_a=true "= true to define p at port_a, false to define m_flow"
    annotation (Dialog(group="Model Structure", tab="Advanced"));
  parameter Boolean exposeState_b=false "= true to define p at port_b, false to define m_flow"
    annotation (Dialog(group="Model Structure", tab="Advanced"));
//   final parameter ModelStructure modelStructure= if exposeState_a == true and exposeState_b == true then ModelStructure.av_vb elseif exposeState_a == true and exposeState_b == false then ModelStructure.av_b
//       elseif exposeState_a == false and exposeState_b == true then ModelStructure.a_vb else ModelStructure.a_v_b
//     "Determines whether flow or volume models are present at the ports"
//     annotation (Dialog(tab="Advanced"), Evaluate=true);
  // Initialization
  parameter Modelica.Fluid.Types.Dynamics momentumDynamics=Dynamics.SteadyState
    "Formulation of momentum balances"
    annotation (Evaluate=true, Dialog(tab="Advanced", group="Dynamics"));
  // Advanced
  input SI.Acceleration g_n=systemTF.g_n "Gravitational acceleration"
    annotation (Dialog(tab="Advanced", group="Inputs"));
  parameter Boolean useInnerPortProperties=false
    "= true to take port properties for flow models from the volumes"
    annotation (Dialog(tab="Advanced"), Evaluate=true);
  parameter Boolean useLumpedPressure=false "= true to lump pressure states together"
    annotation (Dialog(tab="Advanced"), Evaluate=true);
  parameter LumpedLocation lumpPressureAt=LumpedLocation.port_a
    "Location of pressure for flow calculations" annotation (Dialog(tab="Advanced", enable=
          if useLumpedPressure and not (exposeState_a and exposeState_b) then true else false));
  final parameter Integer nFM=if useLumpedPressure then nFMLumped else nFMDistributed
    "# of flow segments in flowModel";
  final parameter Integer nFMDistributed=if not exposeState_a and not exposeState_b then nV +
      1 else if (not exposeState_a and exposeState_b) or (exposeState_a and not exposeState_b)
       then nV else nV - 1 "# of flow segments if not useLumpedPressure";
  final parameter Integer nFMLumped=if not exposeState_a and not exposeState_b then 2 else 1 "# of flow segments if useLumpedPressure";
  final parameter Integer iLumped=integer(nV/2) + 1
    "Index of control volume with representative state if useLumpedPressure"
    annotation (Evaluate=true);
  // Initialization for Closure Models
  final parameter SI.PressureDifference dp_start=p_a_start - p_b_start "Start pressure drop of the pipe";
  final parameter SI.PressureDifference[nFM] dps_start=if useLumpedPressure then if not
      exposeState_a and not exposeState_b then cat(
      1,
      {dp_start/2},
      {dp_start/2}) else {dp_start} else if not exposeState_a and not exposeState_b then
      if nV == 1 then cat(
      1,
      {dp_start/2},
      {dp_start/2}) else cat(
      1,
      {dp_start/(nV + 1)},
      {ps_start[i] - ps_start[i + 1] for i in 1:nV - 1},
      {dp_start/(nV + 1)}) elseif not exposeState_a and exposeState_b then if nV == 1 then {
      dp_start} else cat(
      1,
      {dp_start/nV},
      {ps_start[i] - ps_start[i + 1] for i in 1:nV - 1}) elseif exposeState_a and not
      exposeState_b then if nV == 1 then {dp_start} else cat(
      1,
      {ps_start[i] - ps_start[i + 1] for i in 1:nV - 1},
      {dp_start/nV}) else {ps_start[i] - ps_start[i + 1] for i in 1:nV - 1} "Start pressure drop of each flow segment";
  final parameter SI.MassFlowRate[nFM] m_flowsFM_start=if useLumpedPressure then if
      lumpPressureAt == LumpedLocation.port_a then if not exposeState_a and not exposeState_b
       then cat(
      1,
      {m_flows_start[1]},
      {m_flows_start[1]})/nParallel else {m_flows_start[1]}/nParallel else if not
      exposeState_a and not exposeState_b then cat(
      1,
      {m_flows_start[nV + 1]},
      {m_flows_start[nV + 1]})/nParallel else {m_flows_start[nV + 1]}/nParallel else if not
      exposeState_a and not exposeState_b then m_flows_start/nParallel elseif not
      exposeState_a and exposeState_b then {m_flows_start[i] for i in 1:nV}/nParallel elseif
      exposeState_a and not exposeState_b then {m_flows_start[i] for i in 2:nV + 1}/nParallel
       else {m_flows_start[i] for i in 2:nV}/nParallel "Start mass flow rate of each flow segment, one pipe";
  // Ts_wall and Ts_wallFM have no start value: they equal the temperature of the solid at the heat port or of the fluid,
  // and a tool would take their start value instead of the one of that solid or fluid
  final parameter SI.Temperature[nV] Ts_wall_start=if use_Ts_start then Ts_start else {Medium.temperature_phX(
      ps_start[i],
      hs_start[i],
      Xs_start[i, 1:Medium.nXi]) for i in 1:nV} "Deprecated: not used, removed in 2.0.0";
  final parameter SI.Temperature[nFM + 1] Ts_wallFM_start=if useLumpedPressure then if not
      exposeState_a and not exposeState_b then {Ts_wall_start[1],Ts_wall_start[iLumped],Ts_wall_start[nV]}
       elseif exposeState_a and exposeState_b then {Ts_wall_start[1],Ts_wall_start[nV]} elseif
      exposeState_a then {Ts_wall_start[iLumped],Ts_wall_start[nV]} else {Ts_wall_start[1],Ts_wall_start[iLumped]}
       else if not exposeState_a and not exposeState_b then cat(
      1,
      {Ts_wall_start[1]},
      Ts_wall_start,
      {Ts_wall_start[nV]}) elseif not exposeState_a then cat(
      1,
      {Ts_wall_start[1]},
      Ts_wall_start) elseif not exposeState_b then cat(
      1,
      Ts_wall_start,
      {Ts_wall_start[nV]}) else Ts_wall_start "Deprecated: not used, removed in 2.0.0";
  Medium.ThermodynamicState state_a "State defined by the volume outside port_a";
  Medium.ThermodynamicState state_b "State defined by the volume outside port_b";
  // Flow quantities
  SI.MassFlowRate m_flows[nV + 1] "Mass flow rates across segment boundaries";
  SI.HeatFlowRate H_flows[nV + 1] "Enthalpy flow rates across segment boundaries";
  SI.MassFlowRate[nV + 1,Medium.nXi] mXi_flows
    "Species mass flow rates across segment boundaries";
  SItf.ExtraPropertyFlowRate mC_flows[nV + 1,Medium.nC]
    "Trace substance flow rates across segment boundaries";
  SI.Velocity[nV] vs={0.5*(m_flows[i] + m_flows[i + 1])/mediums[i].d/geometry.crossAreas[i]
      for i in 1:nV} "Mean velocity in each volume";
  SI.Temperature[nV] Ts_wall
    "Wall temperature, or fluid temperature without heat transfer";
  SI.Power[nV] Wb_flows "Mechanical power, p*der(V) etc.";
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts[nV] if use_HeatTransfer "Heat ports at the heat transfer surfaces" annotation (
      Placement(transformation(extent={{-10,50},{10,70}}), iconTransformation(extent={{-10,40},
            {10,60}})));
  HeatAndMassTransfer.Interfaces.MolePort_Flow massPorts[nV](each nC=Medium.nC) if use_TraceMassTransfer "Trace substance ports at the transfer surfaces"
    annotation (Placement(transformation(extent={{-50,50},{-30,70}}),
        iconTransformation(extent={{-50,40},{-30,60}})));
  // Visualization
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  parameter Boolean showDesignFlowDirection = true "= false to hide the flow direction arrow" annotation(Dialog(tab="Visualization"));
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min,val_max=systemTF.val_max, val=summary.T_effective);
protected
  HeatAndMassTransfer.Interfaces.HeatPort_State[nV] heatPorts_int;
  Medium.ThermodynamicState[nFM + 1] statesFM "state vector for flowModel model";
  SI.Temperature[nFM + 1] Ts_wallFM
    "Mean wall temperatures of heat transfer surface";
  SI.Velocity[nFM + 1] vsFM "Mean velocities in flow segments";
  // An open end takes the density of the fluid that crosses it: what enters has the enthalpy and composition behind the port, what
  // leaves those of the end volume. state_a and state_b, for friction, do not tell: useInnerPortProperties sets which of the two they are.
  SI.Density d_flux_a=noEvent(if m_flows[1] >= 0 then Medium.density(Medium.setState_phX(
      port_a.p, inStream(port_a.h_outflow), inStream(port_a.Xi_outflow))) else Medium.density(Medium.setState_phX(
      port_a.p, mediums[1].h, mediums[1].Xi))) "Density of the fluid that crosses port_a";
  SI.Density d_flux_b=noEvent(if m_flows[nV + 1] >= 0 then Medium.density(Medium.setState_phX(
      port_b.p, mediums[nV].h, mediums[nV].Xi)) else Medium.density(Medium.setState_phX(
      port_b.p, inStream(port_b.h_outflow), inStream(port_b.Xi_outflow)))) "Density of the fluid that crosses port_b";
  SI.Density[nFM + 1] dsFM_flux={if i == 1 and not exposeState_a then d_flux_a elseif i == nFM + 1 and not exposeState_b
       then d_flux_b else Medium.density(statesFM[i]) for i in 1:nFM + 1} "Densities for the momentum flows";
  SI.Length dlengthsFM[nFM] "Lengths of flow segments";
  SI.Length[nFM] dheightsFM "Differences in heights between flow segments";
  SI.Length[nFM + 1] dimensionsFM "Hydraulic diameters of flow segments";
  SI.Area[nFM + 1] crossAreasFM "Cross flow areas of flow segments";
  SI.Length[nFM + 1] perimetersFM "Wetted perimeters of flow segments";
  SI.Height[nFM + 1] roughnessesFM "Average heights of surface asperities";
equation
  // Source/sink terms for balance equations
  for i in 1:nV loop
    mbs[i] = m_flows[i] - m_flows[i + 1];
    Ubs[i] = Wb_flows[i] + H_flows[i] - H_flows[i + 1] + heatTransfer.Q_flows[i] + internalHeatGen.Q_flows[i]/nParallel;
    mXibs[i, :] = mXi_flows[i, :] - mXi_flows[i + 1, :];
    mCbs[i, :] =mC_flows [i, :] -mC_flows [i + 1, :] + traceMassTransfer.mC_flows[i,:] + internalTraceGen.mC_flows[i, :]/nParallel;
  end for;
  // Heat Transfer connections
   connect(heatTransfer.heatPorts, heatPorts) annotation (Line(
       points={{-12,60},{-12,60},{0,60}},
       color={191,0,0},
       thickness=0.5));
   connect(heatPorts_int,heatTransfer.heatPorts);
   if not use_HeatTransfer then
     Ts_wall = mediums.T;
   else
     Ts_wall = heatPorts_int.T;
   end if;
  // Trace Mass Transfer connections
  connect(traceMassTransfer.massPorts, massPorts) annotation (Line(
      points={{-52,60},{-40,60}},
      color={0,140,72},
      thickness=0.5));
  // Boundary Conditions
   port_a.m_flow/nParallel = m_flows[1];
   port_b.m_flow/nParallel =-m_flows[nV + 1];
   port_a.h_outflow = mediums[1].h;
   port_b.h_outflow = mediums[nV].h;
   port_a.Xi_outflow = mediums[1].Xi;
   port_b.Xi_outflow = mediums[nV].Xi;
   port_a.C_outflow = Cs[1, :];
   port_b.C_outflow = Cs[nV, :];
   if useInnerPortProperties and nV > 0 then
     state_a = Medium.setState_phX(
       port_a.p,
       mediums[1].h,
       mediums[1].Xi);
     state_b = Medium.setState_phX(
       port_b.p,
       mediums[nV].h,
       mediums[nV].Xi);
   else
     state_a = Medium.setState_phX(
       port_a.p,
       inStream(port_a.h_outflow),
       inStream(port_a.Xi_outflow));
     state_b = Medium.setState_phX(
       port_b.p,
       inStream(port_b.h_outflow),
       inStream(port_b.Xi_outflow));
   end if;
 // Distributed flow quantities, upwind discretization
  H_flows[1] = semiLinear(
    port_a.m_flow,
    inStream(port_a.h_outflow),
    mediums[1].h)/nParallel;
  mXi_flows[1, :] = semiLinear(
    port_a.m_flow,
    inStream(port_a.Xi_outflow),
    mediums[1].Xi)/nParallel;
  mC_flows[1, :] = semiLinear(
    port_a.m_flow,
    inStream(port_a.C_outflow),
    Cs[1, :])/nParallel;
  for i in 2:nV loop
    H_flows[i] = semiLinear(
      m_flows[i],
      mediums[i - 1].h,
      mediums[i].h);
    mXi_flows[i, :] = semiLinear(
      m_flows[i],
      mediums[i - 1].Xi,
      mediums[i].Xi);
    mC_flows[i, :] = semiLinear(
      m_flows[i],
      Cs[i - 1, :],
      Cs[i, :]);
  end for;
  H_flows[nV + 1] = -semiLinear(
    port_b.m_flow,
    inStream(port_b.h_outflow),
    mediums[nV].h)/nParallel;
  mXi_flows[nV + 1, :] = -semiLinear(
    port_b.m_flow,
    inStream(port_b.Xi_outflow),
    mediums[nV].Xi)/nParallel;
  mC_flows[nV + 1, :] = -semiLinear(
    port_b.m_flow,
    inStream(port_b.C_outflow),
    Cs[nV, :])/nParallel;
  // Wb_flow = v*A*dpdx + v*F_fric
  //         = v*A*dpdx + v*A*flowModel.dp_fg - v*A*dp_grav
  // Each volume takes half of each neighbouring flow segment, its pressure change and its losses
  // (friction and minor losses) alike; a segment between a port and the first or last
  // state goes wholly to that volume. In steady flow the pressure change and the losses cancel.
  // The loss terms stay written inline: a helper variable for their sum changed how OpenModelica
  // solves the pipe, and a sudden pressure step then failed even without loss coefficients.
   if nV == 1 or useLumpedPressure then
     Wb_flows = geometry.dxs*(((vs .* geometry.crossAreas)*geometry.dxs)*((port_b.p - port_a.p) + (sum(flowModel.dps_fg) + sum(flowModel.dps_K)) - g_n*(geometry.dheights*mediums.d)));
   else
     if exposeState_a and exposeState_b or exposeState_a and not exposeState_b then
       Wb_flows[2:nV - 1] = {vs[i]*geometry.crossAreas[i]*((mediums[i + 1].p - mediums[i - 1].p)/2 + ((flowModel.dps_fg[i - 1] + flowModel.dps_K[i - 1]) + (flowModel.dps_fg[i] + flowModel.dps_K[i]))/2 - g_n*geometry.dheights[i]*mediums[i].d) for i in 2:nV - 1};
    else
       Wb_flows[2:nV - 1] = {vs[i]*geometry.crossAreas[i]*((mediums[i + 1].p - mediums[i - 1].p)/2 + ((flowModel.dps_fg[i] + flowModel.dps_K[i]) + (flowModel.dps_fg[i + 1] + flowModel.dps_K[i + 1]))/2 - g_n*geometry.dheights[i]*mediums[i].d) for i in 2:nV - 1};
     end if;
     if exposeState_a and exposeState_b then
       Wb_flows[1] = vs[1]*geometry.crossAreas[1]*((mediums[2].p - mediums[1].p)/2 + (flowModel.dps_fg[1] + flowModel.dps_K[1])/2 - g_n*geometry.dheights[1]*mediums[1].d);
       Wb_flows[nV] = vs[nV]*geometry.crossAreas[nV]*((mediums[nV].p - mediums[nV - 1].p)/2 + (flowModel.dps_fg[nV - 1] + flowModel.dps_K[nV - 1])/2 - g_n*geometry.dheights[nV]*mediums[nV].d);
     elseif exposeState_a and not exposeState_b then
       Wb_flows[1] = vs[1]*geometry.crossAreas[1]*((mediums[2].p - mediums[1].p)/2 + (flowModel.dps_fg[1] + flowModel.dps_K[1])/2 - g_n*geometry.dheights[1]*mediums[1].d);
       Wb_flows[nV] = vs[nV]*geometry.crossAreas[nV]*((mediums[nV].p - mediums[nV - 1].p)/2 + (port_b.p - mediums[nV].p) + (flowModel.dps_fg[nV - 1] + flowModel.dps_K[nV - 1])/2 + (flowModel.dps_fg[nV] + flowModel.dps_K[nV]) - g_n*geometry.dheights[nV]*mediums[nV].d);
     elseif not exposeState_a and exposeState_b then
       Wb_flows[1] = vs[1]*geometry.crossAreas[1]*((mediums[2].p - mediums[1].p)/2 + (mediums[1].p - port_a.p) + (flowModel.dps_fg[1] + flowModel.dps_K[1]) + (flowModel.dps_fg[2] + flowModel.dps_K[2])/2 - g_n*geometry.dheights[1]*mediums[1].d);
       Wb_flows[nV] = vs[nV]*geometry.crossAreas[nV]*((mediums[nV].p - mediums[nV - 1].p)/2 + (flowModel.dps_fg[nV] + flowModel.dps_K[nV])/2 - g_n*geometry.dheights[nV]*mediums[nV].d);
     elseif not exposeState_a and not exposeState_b then
       Wb_flows[1] = vs[1]*geometry.crossAreas[1]*((mediums[2].p - mediums[1].p)/2 + (mediums[1].p - port_a.p) + (flowModel.dps_fg[1] + flowModel.dps_K[1]) + (flowModel.dps_fg[2] + flowModel.dps_K[2])/2 - g_n*geometry.dheights[1]*mediums[1].d);
       Wb_flows[nV] = vs[nV]*geometry.crossAreas[nV]*((mediums[nV].p - mediums[nV - 1].p)/2 + (port_b.p - mediums[nV].p) + (flowModel.dps_fg[nV] + flowModel.dps_K[nV])/2 + (flowModel.dps_fg[nV + 1] + flowModel.dps_K[nV + 1]) - g_n*geometry.dheights[nV]*mediums[nV].d);
     else
       assert(false, "Unknown model structure");
     end if;
   end if;
  /*##########################################################################*/
  /*                    Dimension-1 Flow Model Definitions                    */
  /*##########################################################################*/
  if exposeState_a and exposeState_b then
    assert(nV > 1, "nV must be > 1 if exposeState_a and exposeState_b = true");
  end if;
  /************************************************************************/
  /*                      Lumped Pressure Model                           */
  /************************************************************************/
  if useLumpedPressure then
    if not (exposeState_a and exposeState_b) then
      // all pressures are equal
      if lumpPressureAt == LumpedLocation.port_a then
        fill(mediums[1].p, nV - 1) = mediums[2:nV].p;
      elseif lumpPressureAt == LumpedLocation.port_b then
        fill(mediums[nV].p, nV - 1) = mediums[1:nV - 1].p;
      else
        assert(false, "Unknown lumped pressure location");
      end if;
    elseif nV > 2 then
      // need two pressures
      fill(mediums[1].p, iLumped - 2) = mediums[2:iLumped - 1].p;
      fill(mediums[nV].p, nV - iLumped) = mediums[iLumped:nV - 1].p;
    end if;
    if exposeState_a and exposeState_b then
      m_flows[iLumped] =flowModel.m_flows[1];
      port_a.p = mediums[1].p;
      port_b.p = mediums[nV].p;
      statesFM[1] = mediums[1].state;
      statesFM[2] = mediums[nV].state;
      vsFM[1] = vs[1:iLumped - 1]*geometry.dlengths[1:iLumped - 1]/sum(geometry.dlengths[1:
        iLumped - 1]);
      vsFM[2] =vs[iLumped:nV]*geometry.dlengths[iLumped:nV]/sum(geometry.dlengths[iLumped:
        nV]);
      Ts_wallFM[1] = Ts_wall[1];
      Ts_wallFM[2] =Ts_wall[nV];
    elseif exposeState_a and not exposeState_b then
      m_flows[nV + 1] = flowModel.m_flows[1];
      port_a.p = mediums[1].p;
      statesFM[1] = mediums[iLumped].state;
      statesFM[2] = state_b;
      vsFM[1] = vs*geometry.dlengths/sum(geometry.dlengths);
      vsFM[2] =m_flows[nV + 1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[1] = Ts_wall[iLumped];
      Ts_wallFM[2] =Ts_wall[nV];
    elseif not exposeState_a and exposeState_b then
      m_flows[1] =flowModel.m_flows[1];
      port_b.p = mediums[nV].p;
      statesFM[1] = state_a;
      statesFM[2] = mediums[iLumped].state;
      vsFM[1] = m_flows[1]/d_flux_a/geometry.crossAreas[1];
      vsFM[2] = vs*geometry.dlengths/sum(geometry.dlengths);
      Ts_wallFM[1] = Ts_wall[1];
      Ts_wallFM[2] = Ts_wall[iLumped];
    elseif not exposeState_a and not exposeState_b then
      m_flows[1] =flowModel.m_flows[1];
      m_flows[nV + 1] = flowModel.m_flows[2];
      statesFM[1] = state_a;
      statesFM[2] = mediums[iLumped].state;
      statesFM[3] = state_b;
      vsFM[1] = m_flows[1]/d_flux_a/geometry.crossAreas[1];
      vsFM[2] = vs*geometry.dlengths/sum(geometry.dlengths);
      vsFM[3] =m_flows[nV + 1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[1] = Ts_wall[1];
      Ts_wallFM[2] = Ts_wall[iLumped];
      Ts_wallFM[3] =Ts_wall[nV];
    else
      assert(false, "Unknown model structure");
    end if;
    // Geometry
    if not (not exposeState_a and not exposeState_b) then
      dlengthsFM[1] = sum(geometry.dlengths);
      dheightsFM[1] = sum(geometry.dheights);
      if nV == 1 then
        dimensionsFM[1:2] = {geometry.dimensions[1], geometry.dimensions[1]};
        crossAreasFM[1:2] = {geometry.crossAreas[1],geometry.crossAreas[1]};
        perimetersFM[1:2] = {geometry.perimeters[1], geometry.perimeters[1]};
        roughnessesFM[1:2] = {geometry.roughnesses[1],geometry.roughnesses[1]};
      else
        // nV > 1
        dimensionsFM[1:2] ={sum(geometry.dimensions[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.dimensions[iLumped:nV])/(nV - iLumped + 1)};
        crossAreasFM[1:2] ={sum(geometry.crossAreas[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.crossAreas[iLumped:nV])/(nV - iLumped + 1)};
        perimetersFM[1:2] ={sum(geometry.perimeters[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.perimeters[iLumped:nV])/(nV - iLumped + 1)};
        roughnessesFM[1:2] ={sum(geometry.roughnesses[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.roughnesses[iLumped:nV])/(nV - iLumped + 1)};
      end if;
    else
      if nV == 1 then
        dlengthsFM[1:2] = {geometry.dlengths[1]/2,geometry.dlengths[1]/2};
        dheightsFM[1:2] = {geometry.dheights[1]/2,geometry.dheights[1]/2};
        dimensionsFM[1:3] = {geometry.dimensions[1], geometry.dimensions[1], geometry.dimensions[1]};
        crossAreasFM[1:3] = {geometry.crossAreas[1],geometry.crossAreas[1],geometry.crossAreas[
          1]};
        perimetersFM[1:3] = {geometry.perimeters[1], geometry.perimeters[1], geometry.perimeters[1]};
        roughnessesFM[1:3] = {geometry.roughnesses[1],geometry.roughnesses[1],geometry.roughnesses[
          1]};
      else
        // nV > 1
        dlengthsFM[1:2] = {sum(geometry.dlengths[1:iLumped - 1]),sum(geometry.dlengths[
          iLumped:nV])};
        dheightsFM[1:2] = {sum(geometry.dheights[1:iLumped - 1]),sum(geometry.dheights[
          iLumped:nV])};
        dimensionsFM[1:3] ={sum(geometry.dimensions[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.dimensions)/nV,sum(geometry.dimensions[iLumped:nV])/(nV - iLumped + 1)};
        crossAreasFM[1:3] ={sum(geometry.crossAreas[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.crossAreas)/nV,sum(geometry.crossAreas[iLumped:nV])/(nV - iLumped + 1)};
        perimetersFM[1:3] ={sum(geometry.perimeters[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.perimeters)/nV,sum(geometry.perimeters[iLumped:nV])/(nV - iLumped + 1)};
        roughnessesFM[1:3] ={sum(geometry.roughnesses[1:iLumped - 1])/(iLumped - 1),sum(
          geometry.roughnesses)/nV,sum(geometry.roughnesses[iLumped:nV])/(nV - iLumped + 1)};
      end if;
    end if;
  else
    if exposeState_a and exposeState_b then
      /************************************************************************/
      /*             1.a Model Structure (true, true) (i.e., v_v)             */
      /************************************************************************/
      //nFM = nV-1
      // Connections
      m_flows[2:nV] = flowModel.m_flows[1:nV - 1];
      /* Boundary Ports */
      // Left Boundary
      port_a.p = mediums[1].p;
      // Right Boundary
      port_b.p = mediums[nV].p;
      /* State Variables */
      statesFM[1:nFM+1] = mediums[1:nV].state;
      vsFM[1:nFM+1] = vs;
      Ts_wallFM[1:nFM+1] = Ts_wall[1:nV];
      /* Geometry Variables */
      crossAreasFM = geometry.crossAreas;
      dimensionsFM = geometry.dimensions;
      perimetersFM = geometry.perimeters;
      roughnessesFM = geometry.roughnesses;
       if nFM == 1 then
         dlengthsFM[1] = geometry.dlengths[1] + geometry.dlengths[2];
         dheightsFM[1] = geometry.dheights[1] + geometry.dheights[2];
       else
         dlengthsFM[1:nFM] = cat(1, {geometry.dlengths[1] + 0.5*geometry.dlengths[2]}, 0.5*(geometry.dlengths[2:nV-2] + geometry.dlengths[3:nV-1]), {0.5*geometry.dlengths[nV-1] + geometry.dlengths[nV]});
         dheightsFM[1:nFM] = cat(1, {geometry.dheights[1] + 0.5*geometry.dheights[2]}, 0.5*(geometry.dheights[2:nV-2] + geometry.dheights[3:nV-1]), {0.5*geometry.dheights[nV-1] + geometry.dheights[nV]});
       end if;
    elseif exposeState_a and not exposeState_b then
      /************************************************************************/
      /*             1.b Model Structure (true, false) (i.e., v_)             */
      /************************************************************************/
      //nFM = nV
      // Connections
      m_flows[2:nV + 1] = flowModel.m_flows[1:nV];
      /* Boundary Ports */
      // Left Boundary
      port_a.p = mediums[1].p;
      // Right Boundary - set by connecting model
      /* State Variables */
      statesFM[1:nFM] = mediums[1:nV].state;
      vsFM[1:nFM] = vs;
      Ts_wallFM[1:nFM] = Ts_wall[1:nV];
      statesFM[nFM + 1] = state_b;
      vsFM[nFM + 1] = m_flows[nV + 1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[nFM + 1] =Ts_wall[nV];
      /* Geometry Variables */
      crossAreasFM[1:nFM+1] = cat(1, geometry.crossAreas[1:nV], {geometry.crossAreas[nV]});
      dimensionsFM[1:nFM+1] = cat(1, geometry.dimensions[1:nV], {geometry.dimensions[nV]});
      perimetersFM[1:nFM+1] = cat(1, geometry.perimeters[1:nV], {geometry.perimeters[nV]});
      roughnessesFM[1:nFM+1] = cat(1, geometry.roughnesses[1:nV], {geometry.roughnesses[nV]});
      if nFM == 1 then
        dlengthsFM[1] = geometry.dlengths[1];
        dheightsFM[1] = geometry.dheights[1];
      else
        dlengthsFM[1] = geometry.dlengths[1] + 0.5*geometry.dlengths[2];
        dheightsFM[1] = geometry.dheights[1] + 0.5*geometry.dheights[2];
        for i in 2:nFM - 1 loop
          dlengthsFM[i] = 0.5*(geometry.dlengths[i] + geometry.dlengths[i + 1]);
          dheightsFM[i] = 0.5*(geometry.dheights[i] + geometry.dheights[i + 1]);
        end for;
        dlengthsFM[nFM] = 0.5*geometry.dlengths[nFM];
        dheightsFM[nFM] = 0.5*geometry.dheights[nFM];
      end if;
    elseif not exposeState_a and exposeState_b then
      /************************************************************************/
      /*             1.c Model Structure (false, true) (i.e., _v)             */
      /************************************************************************/
      //nFM = nV
      // Connections
      m_flows[1:nV] = flowModel.m_flows[1:nV];
      /* Boundary Ports */
      // Left Boundary - set by connecting model
      // Right Boundary
      port_b.p = mediums[nV].p;
      /* State Variables */
      statesFM[1] = state_a;
      vsFM[1] = m_flows[1]/d_flux_a/geometry.crossAreas[1];
      Ts_wallFM[1] = Ts_wall[1];
      statesFM[2:nFM+1] = mediums[1:nV].state;
      vsFM[2:nFM+1] = vs;
      Ts_wallFM[2:nFM+1] = Ts_wall[1:nV];
      /* Geometry Variables */
      crossAreasFM[1:nFM+1] = cat(1, {geometry.crossAreas[1]}, geometry.crossAreas[1:nV]);
      dimensionsFM[1:nFM+1] = cat(1, {geometry.dimensions[1]}, geometry.dimensions[1:nV]);
      perimetersFM[1:nFM+1] = cat(1, {geometry.perimeters[1]}, geometry.perimeters[1:nV]);
      roughnessesFM[1:nFM+1] = cat(1, {geometry.roughnesses[1]}, geometry.roughnesses[1:nV]);
      if nFM == 1 then
        dlengthsFM[1] = geometry.dlengths[1];
        dheightsFM[1] = geometry.dheights[1];
      else
        dlengthsFM[1] = 0.5*geometry.dlengths[1];
        dheightsFM[1] = 0.5*geometry.dheights[1];
        for i in 2:nFM - 1 loop
          dlengthsFM[i] = 0.5*(geometry.dlengths[i - 1] + geometry.dlengths[i]);
          dheightsFM[i] = 0.5*(geometry.dheights[i - 1] + geometry.dheights[i]);
        end for;
        dlengthsFM[nFM] = 0.5*geometry.dlengths[nFM - 1] + geometry.dlengths[nFM];
        dheightsFM[nFM] = 0.5*geometry.dheights[nFM - 1] + geometry.dheights[nFM];
      end if;
    elseif not exposeState_a and not exposeState_b then
      /************************************************************************/
      /*            1.d Model Structure (false, false) (i.e., _v_)            */
      /************************************************************************/
      //nFM = nV+1;
      // Connections
      m_flows[1:nV + 1] = flowModel.m_flows[1:nV + 1];
      /* Boundary Ports */
      // Left Boundary - set by connecting model
      // Right Boundary - set by connecting model
      /* State Variables */
      statesFM[1] = state_a;
      vsFM[1] = m_flows[1]/d_flux_a/geometry.crossAreas[1];
      Ts_wallFM[1] = Ts_wall[1];
      statesFM[2:nFM] = mediums[1:nV].state;
      vsFM[2:nFM] = vs;
      Ts_wallFM[2:nFM] = Ts_wall[1:nV];
      statesFM[nFM + 1] = state_b;
      vsFM[nFM + 1] = m_flows[nV+1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[nFM + 1] =Ts_wall[nV];
      /* Geometry Variables */
      crossAreasFM[1:nFM+1] = cat(1, {geometry.crossAreas[1]}, geometry.crossAreas[1:nV], {geometry.crossAreas[nV]});
      dimensionsFM[1:nFM+1] = cat(1, {geometry.dimensions[1]}, geometry.dimensions[1:nV], {geometry.dimensions[nV]});
      perimetersFM[1:nFM+1] = cat(1, {geometry.perimeters[1]}, geometry.perimeters[1:nV], {geometry.perimeters[nV]});
      roughnessesFM[1:nFM+1] = cat(1, {geometry.roughnesses[1]}, geometry.roughnesses[1:nV], {geometry.roughnesses[nV]});
      dlengthsFM[1:nFM] = cat(1, {0.5*geometry.dlengths[1]}, 0.5*(geometry.dlengths[1:nV-1] + geometry.dlengths[2:nV]), {0.5*geometry.dlengths[nV]});
      dheightsFM[1:nFM] = cat(1, {0.5*geometry.dheights[1]}, 0.5*(geometry.dheights[1:nV-1] + geometry.dheights[2:nV]), {0.5*geometry.dheights[nV]});
    else
      assert(false, "Unknown model structure");
    end if;
  end if;
  annotation (
    defaultComponentName="pipe",
    Documentation(info="<html>
<p>Older form of <a href=\"modelica://TRANSFORM.Fluid.Pipes.GenericPipe_MultiTransferSurface\">GenericPipe_MultiTransferSurface</a> with one heat transfer surface in each volume, kept for existing models. It is to be removed in favor of that model, so use that one in new models. The page of that model explains the balances and the parameters that both have. Side fluid ports and heat conduction in the fluid are only there.</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Pipes/GenericPipe.html\">Pipe with heat transfer</a> (web page).</p>
</html>", revisions="<html>
<ul>
<li><i>5 Dec 2008</i>
    by Michael Wetter:<br>
       Modified mass balance for trace substances. With the new formulation, the trace substances masses <code>mC</code> are stored
       in the same way as the species <code>mXi</code>.</li>
<li><i>Dec 2008</i>
    by R&uuml;diger Franke:<br>
       Derived model from original DistributedPipe models
    <ul>
    <li>moved mass and energy balances to PartialDistributedVolume</li>
    <li>introduced replaceable pressure loss models</li>
    <li>combined all model structures and lumped pressure into one model</li>
    <li>new ModelStructure av_vb, replacing former avb</li>
    </ul></li>
<li><i>04 Mar 2006</i>
    by Katrin Pr&ouml;l&szlig;:<br>
       Model added to the Fluid library</li>
</ul>
</html>"),
    Icon(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
        graphics={
        Ellipse(
          extent={{-92,30},{-108,-30}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_a),
        Ellipse(
          extent={{108,30},{92,-30}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_b),
         Rectangle(
          extent={{-90,40},{90,-40}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor=DynamicSelect({0,127,255}, if showColors then dynColor else {0,127,255})),
        Ellipse(
          extent={{-65,5},{-55,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Line(
          points={{30,40},{30,-40}},
          color={0,0,0},
          pattern=LinePattern.Dash),
        Line(
          points={{-30,40},{-30,-40}},
          color={0,0,0},
          pattern=LinePattern.Dash),
        Ellipse(
          extent={{-5,5},{5,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{55,5},{65,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName)),
        Polygon(
          points={{20,-45},{60,-60},{20,-75},{20,-45}},
          lineColor={0,128,255},
          smooth=Smooth.None,
          fillColor={0,128,255},
          fillPattern=FillPattern.Solid,
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Polygon(
          points={{20,-50},{50,-60},{20,-70},{20,-50}},
          lineColor={255,255,255},
          smooth=Smooth.None,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Line(
          points={{55,-60},{-60,-60}},
          color={0,128,255},
          smooth=Smooth.None,
          visible=DynamicSelect(true,showDesignFlowDirection)),
        Ellipse(
          extent={{12,30},{-12,-30}},
          lineColor={0,140,72},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          origin={-40,50},
          rotation=-90,
          visible=DynamicSelect(true,if use_TraceMassTransfer then (if traceMassTransfer.flagIdeal == 1 then true else false) else false)),
        Ellipse(
          extent={{12,30},{-12,-30}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          origin={0,50},
          rotation=-90,
          visible=DynamicSelect(true,if use_HeatTransfer then (if heatTransfer.flagIdeal == 1 then true else false) else false))}),
    Diagram(coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}})));
end GenericPipe;
