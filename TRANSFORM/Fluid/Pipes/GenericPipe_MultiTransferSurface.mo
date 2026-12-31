within TRANSFORM.Fluid.Pipes;
model GenericPipe_MultiTransferSurface "Pipe model in nV volumes with any number of transfer surfaces"
  import TRANSFORM.Math.linspace_1D;
  import TRANSFORM.Math.linspaceRepeat_1D;
  import TRANSFORM.Fluid.Types.LumpedLocation;
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  BaseClasses.Summary summary(
    T_effective=sum(mediums.T .* ms/sum(ms)),
    T_max=max(mediums.T),
    xpos_norm=summary.xpos/sum(geometry.dlengths),
    xpos={sum({(if j < i then 1 elseif j == i then 0.5 else 0)*geometry.dlengths[j] for j in 1:nV}) for i in 1:nV})
    "Convenience quantities for analysis and visualization"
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
  parameter SI.AbsolutePressure p_b_start=p_a_start + (if m_flow_a_start > 0 then -1e3 elseif m_flow_a_start < 0 then 1e3 else 0) "Pressure at port b"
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
    final Fs_side=Fs_sideFM,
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
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Ideal
    constrainedby
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.PartialHeatTransfer_setT
    "Heat transfer between fluid and wall" annotation (Dialog(group="Heat Transfer", enable=
          use_HeatTransfer), choicesAllMatching=true);
  HeatTransfer heatTransfer(
    final nParallel=nParallel,
    redeclare package Medium = Medium,
    nHT=nV,
    nSurfaces=geometry.nSurfaces,
    states=mediums.state,
    vs=vs,
    dlengths=geometry.dlengths,
    roughnesses=geometry.roughnesses,
    surfaceAreas=geometry.surfaceAreas,
    crossAreas=geometry.crossAreas,
    dimensions=geometry.dimensions,
    Ts_start=Ts_start) "Heat transfer between fluid and wall" annotation (Placement(
        transformation(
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
  // Fluid Conduction Model
  replaceable model FluidConduction =
      TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.None
                                                     constrainedby
    TRANSFORM.Fluid.ClosureRelations.FluidConduction.Models.DistributedVolume_1D.PartialFluidConduction
                                                "Heat conduction in the fluid between neighboring volumes" annotation (Dialog(
        group="Heat Transfer"), choicesAllMatching=true);
  FluidConduction fluidConduction(
    redeclare final package Medium = Medium,
    final nV=nV,
    final crossAreas=geometry.crossAreas,
    final dlengths=geometry.dlengths,
    final dheights=geometry.dheights,
    final m_flows=m_flows[2:nV],
    final g_n=g_n,
    final states=mediums.state) "Heat conduction in the fluid"
    annotation (Placement(transformation(extent={{2,82},{18,98}}, rotation=0)));
  // Trace Mass Transfer Model
  parameter Boolean use_TraceMassTransfer=false "= true to use the TraceMassTransfer model"
    annotation (Dialog(group="Trace Mass Transfer"));
  replaceable model TraceMassTransfer =
      TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.Ideal
    constrainedby
    TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.PartialMassTransfer_setC
    "Trace substance mass transfer" annotation (Dialog(group="Trace Mass Transfer", enable=
          use_TraceMassTransfer), choicesAllMatching=true);
  TraceMassTransfer traceMassTransfer(
    final nParallel=nParallel,
    redeclare package Medium = Medium,
    nMT=nV,
    nSurfaces=geometry.nSurfaces,
    states=mediums.state,
    vs=vs,
    dlengths=geometry.dlengths,
    roughnesses=geometry.roughnesses,
    surfaceAreas=geometry.surfaceAreas,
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
  SI.Temperature[nV,geometry.nSurfaces] Ts_wall
    "Wall temperature, or fluid temperature without heat transfer";
  SI.Power[nV] Wb_flows "Mechanical power, p*der(V) etc.";
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts[nV,geometry.nSurfaces]
                                                             if use_HeatTransfer "Heat ports at the heat transfer surfaces"
    annotation (Placement(transformation(extent={{-10,50},{10,70}}),
        iconTransformation(extent={{-10,40},{10,60}})));
  HeatAndMassTransfer.Interfaces.MolePort_Flow massPorts[nV,geometry.nSurfaces](
     each nC=traceMassTransfer.nC)                                                         if use_TraceMassTransfer "Trace substance ports at the transfer surfaces"
    annotation (Placement(transformation(extent={{-50,50},{-30,70}}),
        iconTransformation(extent={{-50,40},{-30,60}})));
  // Side fluid ports
  parameter Integer iVs[:]=fill(1, 0)
    "Volume of each side fluid port, e.g., {2,5,5}; empty = no side ports"
    annotation (Dialog(group="Side Fluid Ports"), Evaluate=true);
  final parameter Integer nFluidPorts=size(iVs, 1) "Number of side fluid ports";
  // A zero-size array, not a conditional connector with a protected twin: a twin connected
  // to the public port would be a second outside connector and its stream variables would
  // then be set by the connection, clashing with h_outflow below. A conditional connector would
  // also silently drop a connection left behind when iVs is emptied, and would leave the check
  // below for a port connected twice nothing to look at.
  Interfaces.FluidPort_State fluidPorts[nFluidPorts](redeclare each package Medium = Medium)
    "Side fluid ports at the volume states"
    annotation (Placement(visible=size(iVs, 1) > 0, transformation(extent={{30,50},{50,70}}),
        iconTransformation(extent={{30,40},{50,60}})));
  SI.MassFlowRate m_flows_fluidPorts[nFluidPorts]
    "Mass flow rates in through each side port, per parallel component";
  SI.HeatFlowRate H_flows_fluidPorts[nFluidPorts]
    "Enthalpy flow rates in through each side port, per parallel component";
  SI.MassFlowRate mXi_flows_fluidPorts[nFluidPorts,Medium.nXi]
    "Species mass flow rates in through each side port, per parallel component";
  SItf.ExtraPropertyFlowRate mC_flows_fluidPorts[nFluidPorts,Medium.nC]
    "Trace substance flow rates in through each side port, per parallel component";
  SI.Force Fs_V[nV] "Axial momentum flow rates of the side flows that leave, per parallel component";
  SI.MassFlowRate m_flows_V[nV]
    "Mass flow rates in through the side ports of each volume, per parallel component";
  SI.HeatFlowRate H_flows_V[nV]
    "Enthalpy flow rates in through the side ports of each volume, per parallel component";
  SI.MassFlowRate mXi_flows_V[nV,Medium.nXi]
    "Species mass flow rates in through the side ports of each volume, per parallel component";
  SItf.ExtraPropertyFlowRate mC_flows_V[nV,Medium.nC]
    "Trace substance flow rates in through the side ports of each volume, per parallel component";
  // Visualization
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  parameter Boolean showDesignFlowDirection = true "= false to hide the flow direction arrow" annotation(Dialog(tab="Visualization"));
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min,val_max=systemTF.val_max, val=summary.T_effective);
  parameter Boolean calc_Wb = true "= true to include the work Wb_flows in the energy balance" annotation(Dialog(tab="Advanced"));
protected
  HeatAndMassTransfer.Interfaces.HeatPort_State[nV,geometry.nSurfaces] heatPorts_int;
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
  final parameter Integer iVs_lim[nFluidPorts]={max(1, min(nV, iVs[q])) for q in 1:nFluidPorts}
    "iVs limited to 1:nV, so that the check below, not the subscript, reports an entry outside" annotation (Evaluate=true);
  SI.Force[nFM] Fs_sideFM "Axial momentum flow rates of the side flows in flow segments";
  final parameter Integer iF=if exposeState_a then 1 else 0 "Flow model i is at face i + iF";
  SI.Length dlengthsFM[nFM] "Lengths of flow segments";
  SI.Length[nFM] dheightsFM "Differences in heights between flow segments";
  SI.Length[nFM + 1] dimensionsFM "Hydraulic diameters of flow segments";
  SI.Area[nFM + 1] crossAreasFM "Cross flow areas of flow segments";
  SI.Length[nFM + 1] perimetersFM "Wetted perimeters of flow segments";
  SI.Height[nFM + 1] roughnessesFM "Average heights of surface asperities";
  SItf.ExtraPropertyFlowRate mC_flows_traceMassTransferSum[nV,Medium.nC] = {{sum(traceMassTransfer.mC_flows[i,:,k]) for k in 1:Medium.nC} for i in 1:nV};
equation
  // Source/sink terms for balance equations
  for i in 1:nV loop
    mbs[i] = m_flows[i] - m_flows[i + 1] + m_flows_V[i];
    Ubs[i] = Wb_flows[i] + H_flows[i] - H_flows[i + 1] + sum(heatTransfer.Q_flows[i,:]) + internalHeatGen.Q_flows[i]/nParallel + (if i > 1 then fluidConduction.Q_flows[max(i - 1, 1)] else 0) - (if i < nV then fluidConduction.Q_flows[min(i, nV - 1)] else 0) + H_flows_V[i];
    mXibs[i, :] = mXi_flows[i, :] - mXi_flows[i + 1, :] + mXi_flows_V[i, :];
    mCbs[i, :] =mC_flows [i, :] -mC_flows [i + 1, :] + mC_flows_traceMassTransferSum[i,:] + internalTraceGen.mC_flows[i, :]/nParallel + mC_flows_V[i, :];
  end for;
  // Only while a side port draws, so that a short backflow at the start does not stop the run. m_flows, not port_a.m_flow
  // and port_b.m_flow: Dymola uses the limits of those as facts and drops the test.
  if nFluidPorts > 0 then
    assert(allowFlowReversal or sum(noEvent(min(m_flows_V[i], 0)) for i in 1:nV) > -flowModel.m_flow_small or (m_flows[1] > -flowModel.m_flow_small and m_flows[nV + 1] > -flowModel.m_flow_small),
      "Reverting flow occurs at port_a or port_b of a pipe with side ports although allowFlowReversal is false: a side port draws more than the pipe receives");
  end if;
  // Side fluid ports. Each check in its own loop, so that Dymola's message shows only the check that failed.
  for q in 1:nFluidPorts loop
    assert(iVs[q] >= 1 and iVs[q] <= nV, "
each entry of iVs shall be the number of a volume of the pipe, from 1 to nV.
");
  end for;
  // Only one connection allowed to a port to avoid unwanted ideal mixing
  for q in 1:nFluidPorts loop
    assert(cardinality(fluidPorts[q]) <= 1, "
each fluidPorts[q] of the pipe shall at most be connected to one component.
If two or more connections are present, ideal mixing takes
place with these connections, outside the volume, which is usually
not the intention of the modeller. Add another entry to iVs for
another port on that volume.
");
  end for;
  for q in 1:nFluidPorts loop
    fluidPorts[q].p = mediums[iVs_lim[q]].p;
    fluidPorts[q].h_outflow = mediums[iVs_lim[q]].h;
    fluidPorts[q].Xi_outflow = mediums[iVs_lim[q]].Xi;
    fluidPorts[q].C_outflow = Cs[iVs_lim[q], :];
    m_flows_fluidPorts[q] = fluidPorts[q].m_flow/nParallel;
    H_flows_fluidPorts[q] = semiLinear(
      fluidPorts[q].m_flow,
      inStream(fluidPorts[q].h_outflow),
      mediums[iVs_lim[q]].h)/nParallel;
    // inStream element by element: Dymola rejects inStream of a whole Xi_outflow or C_outflow
    // vector of an element of this connector array, empty or not.
    for k in 1:Medium.nXi loop
      mXi_flows_fluidPorts[q, k] = semiLinear(
        fluidPorts[q].m_flow,
        inStream(fluidPorts[q].Xi_outflow[k]),
        mediums[iVs_lim[q]].Xi[k])/nParallel;
    end for;
    for k in 1:Medium.nC loop
      mC_flows_fluidPorts[q, k] = semiLinear(
        fluidPorts[q].m_flow,
        inStream(fluidPorts[q].C_outflow[k]),
        Cs[iVs_lim[q], k])/nParallel;
    end for;
  end for;
  // Sum of the side ports of each volume, zero for a volume without one
  for i in 1:nV loop
    m_flows_V[i] = sum(if iVs[q] == i then m_flows_fluidPorts[q] else 0 for q in 1:nFluidPorts);
    H_flows_V[i] = sum(if iVs[q] == i then H_flows_fluidPorts[q] else 0 for q in 1:nFluidPorts);
    mXi_flows_V[i, :] = {sum(if iVs[q] == i then mXi_flows_fluidPorts[q, k] else 0 for q in 1:nFluidPorts) for k in 1:Medium.nXi};
    mC_flows_V[i, :] = {sum(if iVs[q] == i then mC_flows_fluidPorts[q, k] else 0 for q in 1:nFluidPorts) for k in 1:Medium.nC};
  end for;
  // A flow that leaves through a side port takes the axial momentum of its volume with it; one that enters brings none.
  // Half of it belongs to each flow model at the volume, all of it at an end volume whose state is exposed at the port.
  for i in 1:nV loop
    Fs_V[i] = sum(if iVs[q] == i then semiLinear(m_flows_fluidPorts[q], 0, vs[i]) else 0 for q in 1:nFluidPorts);
  end for;
  if useLumpedPressure then
    if nFM == 1 then
      Fs_sideFM[1] = sum(Fs_V);
    else
      Fs_sideFM = {sum(Fs_V[1:iLumped - 1]),sum(Fs_V[iLumped:nV])};
    end if;
  else
    for i in 1:nFM loop
      Fs_sideFM[i] = (if i + iF >= 2 then (if i + iF == 2 and exposeState_a then 1 else 0.5)*Fs_V[max(i + iF - 1, 1)] else 0)
         + (if i + iF <= nV then (if i + iF == nV and exposeState_b then 1 else 0.5)*Fs_V[min(i + iF, nV)] else 0);
    end for;
  end if;
  // The default area of every surface but the first is zero. With an ideal model a surface needs no area.
  for i in 1:geometry.nSurfaces loop
    if use_HeatTransfer and heatTransfer.flagIdeal == 0 then
      assert(noEvent(sum({geometry.surfaceAreas[j, i] for j in 1:nV}) > 0), "A heat transfer surface of the pipe has no area, so its heat ports carry no convection or radiation: set surfaceArea (or surfaceAreas) of the geometry for each of the nSurfaces surfaces.",
        level=AssertionLevel.warning);
    end if;
    if use_TraceMassTransfer and traceMassTransfer.flagIdeal == 0 then
      assert(noEvent(sum({geometry.surfaceAreas[j, i] for j in 1:nV}) > 0), "A transfer surface of the pipe has no area, so its massPorts carry no trace substance: set surfaceArea (or surfaceAreas) of the geometry for each of the nSurfaces surfaces.",
        level=AssertionLevel.warning);
    end if;
  end for;
  // Heat Transfer connections
  connect(heatPorts_int,heatTransfer.heatPorts);
  connect(heatTransfer.heatPorts, heatPorts)
    annotation (Line(points={{-12,60},{0,60},{0,60}}, color={191,0,0}));
  if not use_HeatTransfer then
    for i in 1:geometry.nSurfaces loop
      for j in 1:nV loop
        Ts_wall[j, i] = mediums[j].T;
      end for;
    end for;
  else
    for i in 1:geometry.nSurfaces loop
      for j in 1:nV loop
        Ts_wall[j, i] = heatPorts_int[j, i].T;
      end for;
    end for;
  end if;
  // Trace Mass Transfer connections
  connect(traceMassTransfer.massPorts, massPorts)
    annotation (Line(points={{-52,60},{-40,60}},          color={0,140,72}));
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
  if calc_Wb then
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
  else
    Wb_flows = zeros(nV);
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
      Ts_wallFM[1] = sum(Ts_wall[1,:])/geometry.nSurfaces;
      Ts_wallFM[2] =sum(Ts_wall[nV,:])/geometry.nSurfaces;
    elseif exposeState_a and not exposeState_b then
      m_flows[nV + 1] = flowModel.m_flows[1];
      port_a.p = mediums[1].p;
      statesFM[1] = mediums[iLumped].state;
      statesFM[2] = state_b;
      vsFM[1] = vs*geometry.dlengths/sum(geometry.dlengths);
      vsFM[2] =m_flows[nV + 1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[1] = sum(Ts_wall[iLumped,:])/geometry.nSurfaces;
      Ts_wallFM[2] =sum(Ts_wall[nV,:])/geometry.nSurfaces;
    elseif not exposeState_a and exposeState_b then
      m_flows[1] =flowModel.m_flows[1];
      port_b.p = mediums[nV].p;
      statesFM[1] = state_a;
      statesFM[2] = mediums[iLumped].state;
      vsFM[1] = m_flows[1]/d_flux_a/geometry.crossAreas[1];
      vsFM[2] = vs*geometry.dlengths/sum(geometry.dlengths);
      Ts_wallFM[1] = sum(Ts_wall[1,:])/geometry.nSurfaces;
      Ts_wallFM[2] = sum(Ts_wall[iLumped,:])/geometry.nSurfaces;
    elseif not exposeState_a and not exposeState_b then
      m_flows[1] =flowModel.m_flows[1];
      m_flows[nV + 1] = flowModel.m_flows[2];
      statesFM[1] = state_a;
      statesFM[2] = mediums[iLumped].state;
      statesFM[3] = state_b;
      vsFM[1] = m_flows[1]/d_flux_a/geometry.crossAreas[1];
      vsFM[2] = vs*geometry.dlengths/sum(geometry.dlengths);
      vsFM[3] =m_flows[nV + 1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[1] = sum(Ts_wall[1,:])/geometry.nSurfaces;
      Ts_wallFM[2] = sum(Ts_wall[iLumped,:])/geometry.nSurfaces;
      Ts_wallFM[3] =sum(Ts_wall[nV,:])/geometry.nSurfaces;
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
      for i in 1:nFM + 1 loop
        statesFM[i] = mediums[i].state;
        vsFM[i] = vs[i];
        Ts_wallFM[i] = sum(Ts_wall[i,:])/geometry.nSurfaces;
      end for;
      /* Geometry Variables */
      for i in 1:nFM + 1 loop
        crossAreasFM[i] = geometry.crossAreas[i];
        dimensionsFM[i] = geometry.dimensions[i];
        perimetersFM[i] = geometry.perimeters[i];
        roughnessesFM[i] = geometry.roughnesses[i];
      end for;
      if nFM == 1 then
        dlengthsFM[1] = geometry.dlengths[1] + geometry.dlengths[2];
        dheightsFM[1] = geometry.dheights[1] + geometry.dheights[2];
      else
        dlengthsFM[1] = geometry.dlengths[1] + 0.5*geometry.dlengths[2];
        dheightsFM[1] = geometry.dheights[1] + 0.5*geometry.dheights[2];
        for i in 2:nFM - 1 loop
          dlengthsFM[i] = 0.5*(geometry.dlengths[i] + geometry.dlengths[i + 1]);
          dheightsFM[i] = 0.5*(geometry.dheights[i] + geometry.dheights[i + 1]);
        end for;
        dlengthsFM[nFM] = 0.5*geometry.dlengths[nFM] + geometry.dlengths[nFM + 1];
        dheightsFM[nFM] = 0.5*geometry.dheights[nFM] + geometry.dheights[nFM + 1];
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
      for i in 1:nFM loop
        statesFM[i] = mediums[i].state;
        vsFM[i] = vs[i];
        Ts_wallFM[i] = sum(Ts_wall[i,:])/geometry.nSurfaces;
      end for;
      statesFM[nFM + 1] = state_b;
      vsFM[nFM + 1] = m_flows[nFM + 1]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[nFM + 1] =sum(Ts_wall[nV,:])/geometry.nSurfaces;
      /* Geometry Variables */
      for i in 1:nFM loop
        crossAreasFM[i] = geometry.crossAreas[i];
        dimensionsFM[i] = geometry.dimensions[i];
        perimetersFM[i] = geometry.perimeters[i];
        roughnessesFM[i] = geometry.roughnesses[i];
      end for;
      crossAreasFM[nFM + 1] = geometry.crossAreas[nV];
      dimensionsFM[nFM + 1] = geometry.dimensions[nV];
      perimetersFM[nFM + 1] = geometry.perimeters[nV];
      roughnessesFM[nFM + 1] = geometry.roughnesses[nV];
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
      Ts_wallFM[1] = sum(Ts_wall[1,:])/geometry.nSurfaces;
      for i in 2:nFM + 1 loop
        statesFM[i] = mediums[i - 1].state;
        vsFM[i] = vs[i - 1];
        Ts_wallFM[i] = sum(Ts_wall[i - 1,:])/geometry.nSurfaces;
      end for;
      /* Geometry Variables */
      crossAreasFM[1] = geometry.crossAreas[1];
      dimensionsFM[1] = geometry.dimensions[1];
      perimetersFM[1] = geometry.perimeters[1];
      roughnessesFM[1] = geometry.roughnesses[1];
      for i in 2:nFM + 1 loop
        crossAreasFM[i] = geometry.crossAreas[i - 1];
        dimensionsFM[i] = geometry.dimensions[i - 1];
        perimetersFM[i] = geometry.perimeters[i - 1];
        roughnessesFM[i] = geometry.roughnesses[i - 1];
      end for;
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
      Ts_wallFM[1] = sum(Ts_wall[1,:])/geometry.nSurfaces;
      for i in 2:nFM loop
        statesFM[i] = mediums[i - 1].state;
        vsFM[i] = vs[i - 1];
        Ts_wallFM[i] = sum(Ts_wall[i - 1,:])/geometry.nSurfaces;
      end for;
      statesFM[nFM + 1] = state_b;
      vsFM[nFM + 1] = m_flows[nFM]/d_flux_b/geometry.crossAreas[nV];
      Ts_wallFM[nFM + 1] =sum(Ts_wall[nV,:])/geometry.nSurfaces;
      /* Geometry Variables */
      crossAreasFM[1] = geometry.crossAreas[1];
      dimensionsFM[1] = geometry.dimensions[1];
      perimetersFM[1] = geometry.perimeters[1];
      roughnessesFM[1] = geometry.roughnesses[1];
      for i in 2:nFM loop
        crossAreasFM[i] = geometry.crossAreas[i - 1];
        dimensionsFM[i] = geometry.dimensions[i - 1];
        perimetersFM[i] = geometry.perimeters[i - 1];
        roughnessesFM[i] = geometry.roughnesses[i - 1];
      end for;
      crossAreasFM[nFM + 1] = geometry.crossAreas[nV];
      dimensionsFM[nFM + 1] = geometry.dimensions[nV];
      perimetersFM[nFM + 1] = geometry.perimeters[nV];
      roughnessesFM[nFM + 1] = geometry.roughnesses[nV];
      dlengthsFM[1] = 0.5*geometry.dlengths[1];
      dheightsFM[1] = 0.5*geometry.dheights[1];
      for i in 2:nFM - 1 loop
        dlengthsFM[i] = 0.5*(geometry.dlengths[i - 1] + geometry.dlengths[i]);
        dheightsFM[i] = 0.5*(geometry.dheights[i - 1] + geometry.dheights[i]);
      end for;
      dlengthsFM[nFM] = 0.5*geometry.dlengths[nFM - 1];
      dheightsFM[nFM] = 0.5*geometry.dheights[nFM - 1];
    else
      assert(false, "Unknown model structure");
    end if;
  end if;
  annotation (
    defaultComponentName="pipe",
    Documentation(info="<html>
<p>Flow through a pipe or channel, split along its length into <code>nV</code> volumes. Each volume has its own pressure and temperature and can exchange heat and trace substances at any number of surfaces.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>One temperature across the flow, and one for liquid and vapor.</li>
<li>A sudden change of temperature is smeared out on its way through the pipe.</li>
<li>Where the area changes between two components, the pressure change from the change of velocity is left out.</li>
</ul>
<h4>Use</h4>
<ul>
<li>More volumes follow the temperature along the pipe more closely. Compare a run with twice as many before you trust one.</li>
<li>At each end, <code>exposeState_a</code> and <code>exposeState_b</code> choose whether the pipe gives the pressure (true) or the flow (false). Connect an end that gives the pressure to a component that gives the flow, and the other way round.</li>
</ul>
<p>Order of the volumes and flow segments with <code>useLumpedPressure = false</code>:</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"4\">
<tr><th>exposeState_a</th><th>exposeState_b</th><th>From port_a to port_b</th><th>Flow segments</th></tr>
<tr><td>true</td><td>false</td><td>volume, flow, ..., volume, flow</td><td>nV</td></tr>
<tr><td>false</td><td>true</td><td>flow, volume, ..., flow, volume</td><td>nV</td></tr>
<tr><td>true</td><td>true</td><td>volume, flow, ..., flow, volume; at least 2 volumes</td><td>nV - 1</td></tr>
<tr><td>false</td><td>false</td><td>flow, volume, ..., volume, flow</td><td>nV + 1</td></tr>
</table>
<ul>
<li>For heat transfer, set <code>use_HeatTransfer = true</code> and choose <code>HeatTransfer</code>. With <code>Ideal</code> the wall has the temperature of the fluid.</li>
<li>With more than one surface, set the area of each in <code>Geometry</code>. By default only the first has an area, and the others carry no heat unless the model is <code>Ideal</code>.</li>
<li><code>FluidConduction</code> adds heat conduction along the fluid, for example for a liquid metal at rest. It ends at the ports of the pipe.</li>
<li><code>iVs</code> adds side ports: <code>{2,5,5}</code> gives one on volume 2 and two on volume 5. They have no resistance of their own; use one connection for each. Check the connections after a change of the list, because the ports are numbered in its order.</li>
<li>The start values are guesses. <code>FixedInitial</code> fixes them: <code>energyDynamics</code> the temperatures, <code>massDynamics</code> the pressures.</li>
<li>Water that starts or ends to boil in the pipe can make a run stand still or stop. With the default steady momentum balance two settings help. Give all components the medium <code>Modelica.Media.Water.StandardWater(smoothModel=true)</code>. In a pipe that rises or falls, also set <code>useUpstreamScheme = false</code> in the <code>FlowModel</code>; this changes the pressure drop.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/Pipes/GenericPipe_MultiTransferSurface.html\">Pipe with heat transfer</a> (web page).</p>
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
end GenericPipe_MultiTransferSurface;
