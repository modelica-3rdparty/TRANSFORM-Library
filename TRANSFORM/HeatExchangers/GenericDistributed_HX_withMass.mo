within TRANSFORM.HeatExchangers;
model GenericDistributed_HX_withMass
  "Discretized heat exchanger model with heat and trace substance transfer"
  import TRANSFORM.Math.linspace_1D;
  import TRANSFORM.Math.fillArray_1D;
  import TRANSFORM.Math.linspaceRepeat_1D;
  import TRANSFORM.Fluid.Types.LumpedLocation;
  import Modelica.Fluid.Types.Dynamics;
  import TRANSFORM.Math.linspaceRepeat_1D_multi;
  outer TRANSFORM.Fluid.SystemTF systemTF "System properties";
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a_tube(redeclare package Medium =
               Medium_tube) "Tube side port a (design inlet)" annotation (Placement(transformation(extent={{-110,-10},
            {-90,10}}), iconTransformation(extent={{-110,-10},{-90,10}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b_tube(redeclare package Medium =
               Medium_tube) "Tube side port b (design outlet)" annotation (Placement(transformation(extent={{90,-10},
            {110,10}}), iconTransformation(extent={{90,-10},{110,10}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a_shell(redeclare package Medium =
               Medium_shell) "Shell side port a (design inlet)" annotation (Placement(transformation(extent={{90,36},
            {110,56}}), iconTransformation(extent={{90,36},{110,56}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_b_shell(redeclare package Medium =
               Medium_shell) "Shell side port b (design outlet)" annotation (Placement(transformation(extent={{-110,
            36},{-90,56}}), iconTransformation(extent={{-110,36},{-90,56}})));
  parameter Real nParallel=1 "# of identical parallel heat exchangers";
  replaceable model Geometry =
      TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.StraightPipeHX
    constrainedby TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.HeatExchanger.GenericHX
    "Shape and dimensions" annotation (choicesAllMatching=true);
  Geometry geometry(counterCurrent=counterCurrent) "Shape and dimensions"
    annotation (Placement(transformation(extent={{-98,82},{-82,98}})));
  replaceable package Medium_shell =
      Modelica.Media.Interfaces.PartialMedium
     "Shell side medium" annotation (choicesAllMatching=true);
  replaceable package Medium_tube = Modelica.Media.Interfaces.PartialMedium
     "Tube side medium" annotation (choicesAllMatching=true);
  replaceable package Material_wall =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy "Tube wall material"
    annotation (choicesAllMatching=true);
  parameter Boolean counterCurrent=true
    "= true for counter flow, false for parallel flow, both from a to b";
  replaceable model FlowModel_shell =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
    constrainedby TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.PartialDistributedStaggeredFlow
    "Shell side flow models (i.e., momentum, pressure loss, wall friction)"
    annotation (choicesAllMatching=true, Dialog(group="Pressure Loss"));
  replaceable model FlowModel_tube =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
    constrainedby TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.PartialDistributedStaggeredFlow
    "Tube side flow models (i.e., momentum, pressure loss, wall friction)"
    annotation (choicesAllMatching=true, Dialog(group="Pressure Loss"));
  parameter Boolean use_HeatTransfer_tube=true
    "= true to use inner wall heat port (i.e., tube to wall)" annotation (Dialog(group="Heat Transfer"));
  parameter Boolean use_HeatTransfer_shell=true
    "= true to use outer wall heat port (i.e., wall to shell)" annotation (Dialog(group="Heat Transfer"));
  replaceable model HeatTransfer_shell =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Ideal
    constrainedby
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.PartialHeatTransfer_setT
    "Shell side coefficient of heat transfer" annotation (choicesAllMatching=true,
      Dialog(group="Heat Transfer"));
  replaceable model HeatTransfer_tube =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Ideal
    constrainedby
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.PartialHeatTransfer_setT
    "Tube side coefficient of heat transfer" annotation (choicesAllMatching=true,
      Dialog(group="Heat Transfer"));
  replaceable model InternalHeatGen_shell =
      TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration
    constrainedby
    Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration "Shell side internal heat generation"
    annotation (Dialog(group="Heat Transfer"), choicesAllMatching=true);
  replaceable model InternalHeatGen_tube =
      TRANSFORM.Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration
    constrainedby
    Fluid.ClosureRelations.InternalVolumeHeatGeneration.Models.DistributedVolume_1D.GenericHeatGeneration "Tube side internal heat generation"
    annotation (Dialog(group="Heat Transfer"), choicesAllMatching=true);
  replaceable model InternalHeatModel_wall =
      TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.GenericHeatGeneration
    constrainedby
    HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.GenericHeatGeneration "Wall internal heat generation"
    annotation (Dialog(group="Heat Transfer"),choicesAllMatching=true);
  // Shell Initialization
  parameter SI.AbsolutePressure[geometry.nV] ps_start_shell=linspace_1D(
      p_a_start_shell,
      p_b_start_shell,
      geometry.nV) "Pressure" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_a_start_shell=Medium_shell.p_default
    "Pressure at port a" annotation (Dialog(tab="Shell Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_b_start_shell=p_a_start_shell + (if
      m_flow_a_start_shell > 0 then -1e3 elseif m_flow_a_start_shell < 0 then 1e3
       else 0) "Pressure at port b" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Absolute Pressure"));
  parameter Boolean use_Ts_start_shell=true
    "Use T_start if true, otherwise h_start" annotation (Evaluate=true, Dialog(
        tab="Shell Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_shell[geometry.nV]=linspace_1D(
      T_a_start_shell,
      T_b_start_shell,
      geometry.nV) "Temperature" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start_shell));
  parameter SI.Temperature T_a_start_shell=Medium_shell.T_default
    "Temperature at port a" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start_shell));
  parameter SI.Temperature T_b_start_shell=T_a_start_shell
    "Temperature at port b" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start_shell));
  parameter SI.SpecificEnthalpy[geometry.nV] hs_start_shell=if not
      use_Ts_start_shell then linspace_1D(
      h_a_start_shell,
      h_b_start_shell,
      geometry.nV) else {Medium_shell.specificEnthalpy_pTX(
      ps_start_shell[i],
      Ts_start_shell[i],
      Xs_start_shell[i, 1:Medium_shell.nX]) for i in 1:geometry.nV}
    "Specific enthalpy" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_shell));
  parameter SI.SpecificEnthalpy h_a_start_shell=
      Medium_shell.specificEnthalpy_pTX(
      p_a_start_shell,
      T_a_start_shell,
      X_a_start_shell) "Specific enthalpy at port a" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_shell));
  parameter SI.SpecificEnthalpy h_b_start_shell=
      Medium_shell.specificEnthalpy_pTX(
      p_b_start_shell,
      T_b_start_shell,
      X_b_start_shell) "Specific enthalpy at port b" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_shell));
  parameter SI.MassFraction Xs_start_shell[geometry.nV,Medium_shell.nX]=
      linspaceRepeat_1D(
      X_a_start_shell,
      X_b_start_shell,
      geometry.nV) "Mass fraction" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium_shell.nXi > 0));
  parameter SI.MassFraction X_a_start_shell[Medium_shell.nX]=Medium_shell.X_default
    "Mass fraction at port a" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Species Mass Fraction"));
  parameter SI.MassFraction X_b_start_shell[Medium_shell.nX]=X_a_start_shell
    "Mass fraction at port b" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Species Mass Fraction"));
  parameter SItf.ExtraProperty Cs_start_shell[geometry.nV,Medium_shell.nC]=
      linspaceRepeat_1D(
      C_a_start_shell,
      C_b_start_shell,
      geometry.nV) "Mass-specific value" annotation (Dialog(
      tab="Shell Initialization",
      group="Start Value: Trace Substances",
      enable=Medium_shell.nC > 0));
  parameter SItf.ExtraProperty C_a_start_shell[Medium_shell.nC]=fill(0,
      Medium_shell.nC) "Mass-specific value at port a" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Trace Substances"));
  parameter SItf.ExtraProperty C_b_start_shell[Medium_shell.nC]=
      C_a_start_shell "Mass-specific value at port b" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Trace Substances"));
  parameter SI.MassFlowRate[geometry.nV + 1] m_flows_start_shell=linspace(
      m_flow_a_start_shell,
      -m_flow_b_start_shell,
      geometry.nV + 1) "Mass flow rates" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_a_start_shell=0 "Mass flow rate at port_a"
    annotation (Dialog(tab="Shell Initialization", group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_b_start_shell=-m_flow_a_start_shell
    "Mass flow rate at port_b" annotation (Dialog(tab="Shell Initialization",
        group="Start Value: Mass Flow Rate"));
  // Tube Initialization
  parameter SI.AbsolutePressure[geometry.nV] ps_start_tube=linspace_1D(
      p_a_start_tube,
      p_b_start_tube,
      geometry.nV) "Pressure" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_a_start_tube=Medium_tube.p_default
    "Pressure at port a" annotation (Dialog(tab="Tube Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_b_start_tube=p_a_start_tube + (if
      m_flow_a_start_tube > 0 then -1e3 elseif m_flow_a_start_tube < 0 then 1e3
       else 0) "Pressure at port b" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Absolute Pressure"));
  parameter Boolean use_Ts_start_tube=true
    "Use T_start if true, otherwise h_start" annotation (Evaluate=true, Dialog(
        tab="Tube Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_tube[geometry.nV]=linspace_1D(
      T_a_start_tube,
      T_b_start_tube,
      geometry.nV) "Temperature" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start_tube));
  parameter SI.Temperature T_a_start_tube=Medium_tube.T_default
    "Temperature at port a" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start_tube));
  parameter SI.Temperature T_b_start_tube=T_a_start_tube
    "Temperature at port b" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start_tube));
  parameter SI.SpecificEnthalpy[geometry.nV] hs_start_tube=if not
      use_Ts_start_tube then linspace_1D(
      h_a_start_tube,
      h_b_start_tube,
      geometry.nV) else {Medium_tube.specificEnthalpy_pTX(
      ps_start_tube[i],
      Ts_start_tube[i],
      Xs_start_tube[i, 1:Medium_tube.nX]) for i in 1:geometry.nV}
    "Specific enthalpy" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_tube));
  parameter SI.SpecificEnthalpy h_a_start_tube=Medium_tube.specificEnthalpy_pTX(
      p_a_start_tube,
      T_a_start_tube,
      X_a_start_tube) "Specific enthalpy at port a" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_tube));
  parameter SI.SpecificEnthalpy h_b_start_tube=Medium_tube.specificEnthalpy_pTX(
      p_b_start_tube,
      T_b_start_tube,
      X_b_start_tube) "Specific enthalpy at port b" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start_tube));
  parameter SI.MassFraction Xs_start_tube[geometry.nV,Medium_tube.nX]=
      linspaceRepeat_1D(
      X_a_start_tube,
      X_b_start_tube,
      geometry.nV) "Mass fraction" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium_tube.nXi > 0));
  parameter SI.MassFraction X_a_start_tube[Medium_tube.nX]=Medium_tube.X_default
    "Mass fraction at port a" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Species Mass Fraction"));
  parameter SI.MassFraction X_b_start_tube[Medium_tube.nX]=X_a_start_tube
    "Mass fraction at port b" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Species Mass Fraction"));
  parameter SItf.ExtraProperty Cs_start_tube[geometry.nV,Medium_tube.nC]=
      linspaceRepeat_1D(
      C_a_start_tube,
      C_b_start_tube,
      geometry.nV) "Mass-specific value" annotation (Dialog(
      tab="Tube Initialization",
      group="Start Value: Trace Substances",
      enable=Medium_tube.nC > 0));
  parameter SItf.ExtraProperty C_a_start_tube[Medium_tube.nC]=fill(0,
      Medium_tube.nC) "Mass-specific value at port a" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Trace Substances"));
  parameter SItf.ExtraProperty C_b_start_tube[Medium_tube.nC]=C_a_start_tube
    "Mass-specific value at port b" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Trace Substances"));
  parameter SI.MassFlowRate[geometry.nV + 1] m_flows_start_tube=linspace(
      m_flow_a_start_tube,
      -m_flow_b_start_tube,
      geometry.nV + 1) "Mass flow rates" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_a_start_tube=0 "Mass flow rate at port_a"
    annotation (Dialog(tab="Tube Initialization", group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_b_start_tube=-m_flow_a_start_tube
    "Mass flow rate at port_b" annotation (Dialog(tab="Tube Initialization",
        group="Start Value: Mass Flow Rate"));
  // Tube Wall Initialization
  parameter SI.Temperature Ts_start_wall[geometry.nR,geometry.nV]=
      linspaceRepeat_1D(
      Ts_start_wall_tubeSide,
      if counterCurrent then Modelica.Math.Vectors.reverse(
        Ts_start_wall_shellSide) else Ts_start_wall_shellSide,
      geometry.nR) "Tube wall temperature" annotation (Dialog(tab="Wall Initialization",
        group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_wall_tubeSide[geometry.nV]=
      Medium_tube.temperature_phX(
      ps_start_tube,
      hs_start_tube,
      Xs_start_tube) "Tube side wall temperature" annotation (Dialog(tab="Wall Initialization",
        group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_wall_shellSide[geometry.nV]=
      Medium_shell.temperature_phX(
      ps_start_shell,
      hs_start_shell,
      Xs_start_shell) "Shell side wall temperature" annotation (Dialog(tab="Wall Initialization",
        group="Start Value: Temperature"));
  // Advanced
  parameter Modelica.Fluid.Types.Dynamics energyDynamics[3]={Dynamics.DynamicFreeInitial,
      Dynamics.DynamicFreeInitial,Dynamics.DynamicFreeInitial}
    "Formulation of energy balances {shell,tube,tubeWall}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Modelica.Fluid.Types.Dynamics massDynamics[2]=energyDynamics[1:2]
    "Formulation of mass balances {shell,tube}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics[3]={massDynamics[1],massDynamics[2],energyDynamics[3]}
    "Formulation of trace substance balances {shell,tube,tubeWall}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Modelica.Fluid.Types.Dynamics momentumDynamics[2]={Dynamics.SteadyState,
      Dynamics.SteadyState} "Formulation of momentum balances {shell,tube}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Boolean allowFlowReversal_shell=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Advanced", group="Shell Side"));
  parameter Boolean exposeState_a_shell=true
    "= true to define p at port_a, false to define m_flow"
    annotation (Dialog(tab="Advanced", group="Shell Side"));
  parameter Boolean exposeState_b_shell=false
    "= true to define p at port_b, false to define m_flow"
    annotation (Dialog(tab="Advanced", group="Shell Side"));
  parameter Boolean useLumpedPressure_shell=false
    "= true to lump pressure states together"
    annotation (Dialog(tab="Advanced", group="Shell Side"), Evaluate=true);
  parameter LumpedLocation lumpPressureAt_shell=LumpedLocation.port_a
    "Location of pressure for flow calculations" annotation (Dialog(
      tab="Advanced",
      group="Shell Side",
      enable=if useLumpedPressure_shell and exposeState_a_shell and not exposeState_b_shell then true else false), Evaluate=true);
  parameter Boolean useInnerPortProperties_shell=false
    "= true to take port properties for flow models from the volumes"
    annotation (Dialog(tab="Advanced", group="Shell Side"), Evaluate=true);
  parameter Boolean use_slipMass_shell=false
    "= true if the volumes hold the mass and energy of phases that move at different speeds, as the flow model has them"
    annotation (Dialog(tab="Advanced", group="Shell Side"), Evaluate=true);
  parameter Boolean allowFlowReversal_tube=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Advanced", group="Tube Side"));
  parameter Boolean exposeState_a_tube=true
    "= true to define p at port_a, false to define m_flow"
    annotation (Dialog(tab="Advanced", group="Tube Side"));
  parameter Boolean exposeState_b_tube=false
    "= true to define p at port_b, false to define m_flow"
    annotation (Dialog(tab="Advanced", group="Tube Side"));
  parameter Boolean useLumpedPressure_tube=false
    "= true to lump pressure states together"
    annotation (Dialog(tab="Advanced", group="Tube Side"), Evaluate=true);
  parameter LumpedLocation lumpPressureAt_tube=LumpedLocation.port_a
    "Location of pressure for flow calculations" annotation (Dialog(
      tab="Advanced",
      group="Tube Side",
      enable=if useLumpedPressure_tube and exposeState_a_tube and not exposeState_b_tube then true else false), Evaluate=true);
  parameter Boolean useInnerPortProperties_tube=false
    "= true to take port properties for flow models from the volumes"
    annotation (Dialog(tab="Advanced", group="Tube Side"), Evaluate=true);
  parameter Boolean use_slipMass_tube=false
    "= true if the volumes hold the mass and energy of phases that move at different speeds, as the flow model has them"
    annotation (Dialog(tab="Advanced", group="Tube Side"), Evaluate=true);
  parameter Boolean adiabaticDims[2]={false,false}
    "= true to turn off wall conduction in direction {radial, axial}"
    annotation (Dialog(tab="Advanced", group="Tube Wall"));
  Fluid.Pipes.GenericPipe_MultiTransferSurface shell(
    redeclare package Medium = Medium_shell,
    redeclare model HeatTransfer = HeatTransfer_shell,
    use_Ts_start=use_Ts_start_shell,
    p_a_start=p_a_start_shell,
    p_b_start=p_b_start_shell,
    T_a_start=T_a_start_shell,
    T_b_start=T_b_start_shell,
    h_a_start=h_a_start_shell,
    h_b_start=h_b_start_shell,
    ps_start=ps_start_shell,
    hs_start=hs_start_shell,
    Ts_start=Ts_start_shell,
    nParallel=nParallel,
    Ts_wall(start=transpose(TRANSFORM.Math.fillArray_1D(Ts_start_wall_shellSide,
          geometry.nSurfaces_shell))),
    redeclare model FlowModel = FlowModel_shell,
    energyDynamics=energyDynamics[1],
    massDynamics=massDynamics[1],
    traceDynamics=traceDynamics[1],
    allowFlowReversal=allowFlowReversal_shell,
    exposeState_a=exposeState_a_shell,
    exposeState_b=exposeState_b_shell,
    momentumDynamics=momentumDynamics[1],
    useInnerPortProperties=useInnerPortProperties_shell,
    useLumpedPressure=useLumpedPressure_shell,
    use_slipMass=use_slipMass_shell,
    lumpPressureAt=lumpPressureAt_shell,
    m_flow_a_start=m_flow_a_start_shell,
    m_flow_b_start=m_flow_b_start_shell,
    m_flows_start=m_flows_start_shell,
    Xs_start=Xs_start_shell,
    Cs_start=Cs_start_shell,
    X_a_start=X_a_start_shell,
    X_b_start=X_b_start_shell,
    C_a_start=C_a_start_shell,
    C_b_start=C_b_start_shell,
    redeclare model Geometry =
        Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
        nV=geometry.nV,
        crossAreas=geometry.crossAreas_shell,
        perimeters=geometry.perimeters_shell,
        dlengths=geometry.dlengths_shell,
        roughnesses=geometry.roughnesses_shell,
        surfaceAreas=geometry.surfaceAreas_shell,
        dheights=geometry.dheights_shell,
        height_a=geometry.height_a_shell,
        dimensions=geometry.dimensions_shell,
        nSurfaces=geometry.nSurfaces_shell,
        angles=geometry.angles_shell),
    redeclare model InternalHeatGen = InternalHeatGen_shell,
    redeclare model InternalTraceGen = InternalTraceGen_shell,
    use_TraceMassTransfer=use_TraceMassTransfer_shell,
    redeclare model TraceMassTransfer = TraceMassTransfer_shell,
    use_HeatTransfer=use_HeatTransfer_shell) "Shell side fluid"                     annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=180,
        origin={0,46})));
  Fluid.Pipes.GenericPipe_MultiTransferSurface tube(
    redeclare package Medium = Medium_tube,
    redeclare model HeatTransfer = HeatTransfer_tube,
    use_Ts_start=use_Ts_start_tube,
    p_a_start=p_a_start_tube,
    p_b_start=p_b_start_tube,
    T_a_start=T_a_start_tube,
    T_b_start=T_b_start_tube,
    h_a_start=h_a_start_tube,
    h_b_start=h_b_start_tube,
    ps_start=ps_start_tube,
    hs_start=hs_start_tube,
    Ts_start=Ts_start_tube,
    Ts_wall(start=transpose(TRANSFORM.Math.fillArray_1D(Ts_start_wall_tubeSide,
          geometry.nSurfaces_tube))),
    redeclare model FlowModel = FlowModel_tube,
    nParallel=geometry.nTubes*nParallel,
    energyDynamics=energyDynamics[2],
    massDynamics=massDynamics[2],
    traceDynamics=traceDynamics[2],
    allowFlowReversal=allowFlowReversal_tube,
    exposeState_a=exposeState_a_tube,
    exposeState_b=exposeState_b_tube,
    momentumDynamics=momentumDynamics[2],
    useInnerPortProperties=useInnerPortProperties_tube,
    useLumpedPressure=useLumpedPressure_tube,
    use_slipMass=use_slipMass_tube,
    lumpPressureAt=lumpPressureAt_tube,
    m_flow_a_start=m_flow_a_start_tube,
    m_flow_b_start=m_flow_b_start_tube,
    m_flows_start=m_flows_start_tube,
    Xs_start=Xs_start_tube,
    Cs_start=Cs_start_tube,
    X_a_start=X_a_start_tube,
    X_b_start=X_b_start_tube,
    C_a_start=C_a_start_tube,
    C_b_start=C_b_start_tube,
    redeclare model Geometry =
        Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.GenericPipe (
        nV=geometry.nV,
        dimensions=geometry.dimensions_tube,
        dlengths=geometry.dlengths_tube,
        roughnesses=geometry.roughnesses_tube,
        surfaceAreas=geometry.surfaceAreas_tube,
        dheights=geometry.dheights_tube,
        height_a=geometry.height_a_tube,
        crossAreas=geometry.crossAreas_tube,
        perimeters=geometry.perimeters_tube,
        nSurfaces=geometry.nSurfaces_tube,
        angles=geometry.angles_tube),
    redeclare model InternalTraceGen = InternalTraceGen_tube,
    redeclare model InternalHeatGen = InternalHeatGen_tube,
    use_TraceMassTransfer=use_TraceMassTransfer_tube,
    redeclare model TraceMassTransfer = TraceMassTransfer_tube,
    use_HeatTransfer=use_HeatTransfer_tube) "Tube side fluid"                     annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=0,
        origin={0,-80})));
  HeatAndMassTransfer.DiscritizedModels.HMTransfer_2D tubeWall(
    nParallel=tube.nParallel,
    energyDynamics=energyDynamics[3],
    // One node along the tube has no conduction to turn off, and the shut form needs a temperature at both ends
    adiabaticDims={adiabaticDims[1],adiabaticDims[2] and geometry.nV > 1},
    redeclare package Material = Material_wall,
    T_a1_start=sum(Ts_start_wall_tubeSide)/size(Ts_start_wall_tubeSide, 1),
    T_b1_start=sum(Ts_start_wall_shellSide)/size(Ts_start_wall_shellSide, 1),
    T_a2_start=(Ts_start_wall_tubeSide[1] + (if counterCurrent then Ts_start_wall_shellSide[end]
         else Ts_start_wall_shellSide[1]))/2,
    T_b2_start=(Ts_start_wall_tubeSide[end] + (if counterCurrent then Ts_start_wall_shellSide[1]
         else Ts_start_wall_shellSide[end]))/2,
    Ts_start=Ts_start_wall,
    // With one radial node and no ideal side, neither face can hold the state: it is in the middle of the wall
    exposeState_a1=tube.heatTransfer.flagIdeal <> 1 and (geometry.nR > 1 or shell.heatTransfer.flagIdeal == 1),
    exposeState_b1=shell.heatTransfer.flagIdeal <> 1 and (geometry.nR > 1 or tube.heatTransfer.flagIdeal == 1),
    // Without conduction along the tube, only an end that holds the state of its volume has a temperature
    exposeState_a2=exposeState_a_tube or (adiabaticDims[2] or adiabaticDimsMT[2]) and geometry.nV > 1,
    exposeState_b2=exposeState_b_tube or (adiabaticDims[2] or adiabaticDimsMT[2]) and geometry.nV > 1,
    redeclare model Geometry =
        TRANSFORM.HeatAndMassTransfer.ClosureRelations.Geometry.Models.Cylinder_2D_r_z (
        r_inner=geometry.r_inner_wall,
        r_outer=geometry.r_outer_wall,
        dthetas=fill(geometry.angles_wall, geometry.nR),
        length_z=sum(geometry.dlengths_tube),
        drs=geometry.drs,
        nR=geometry.nR,
        nZ=geometry.nV,
        // fill(), not an array comprehension or a function call: OpenModelica treats such a
        // binding as time-varying, which can put the conduction states in a dynamic state set.
        dzs=fill(geometry.dlengths_tube, geometry.nR)),
    traceDynamics=traceDynamics[3],
    Cs_start=Cs_start_wall,
    C_a1_start={sum(Cs_start_wall_tubeSide[:, i])/geometry.nV for i in 1:nC},
    C_b1_start={sum(Cs_start_wall_shellSide[:, i])/geometry.nV for i in 1:nC},
    C_a2_start={(Cs_start_wall_tubeSide[1, i] + (if counterCurrent then Cs_start_wall_shellSide[end,
        i] else Cs_start_wall_shellSide[1, i]))/2 for i in 1:nC},
    C_b2_start={(Cs_start_wall_tubeSide[end, i] + (if counterCurrent then Cs_start_wall_shellSide[1,
        i] else Cs_start_wall_shellSide[end, i]))/2 for i in 1:nC},
    nC=nC,
    redeclare model DiffusionCoeff = DiffusionCoeff_wall,
    redeclare model InternalMassModel = InternalMassModel_wall,
    adiabaticDimsMT={adiabaticDimsMT[1],adiabaticDimsMT[2] and geometry.nV > 1},
    redeclare model InternalHeatModel = InternalHeatModel_wall,
    ds_reference=ds_reference,
    use_nCs_scaled=use_nCs_scaled,
    C_nominal=C_nominal_wall) "Tube wall" annotation (Placement(transformation(
        extent={{-10,10},{10,-10}},
        rotation=90,
        origin={0,-34})));
  TRANSFORM.HeatExchangers.BaseClasses.Summary summary(
    R_shell=if shell.heatTransfer.flagIdeal == 1 then 0 else 1/max(Modelica.Constants.eps, sum({shell.heatTransfer.CFs[i, 1]*shell.heatTransfer.alphas[
        i, 1]*shell.geometry.surfaceAreas[i, 1] for i in 1:shell.nV})*shell.nParallel),
    R_tubeWall=log(tubeWall.geometry.r_outer/tubeWall.geometry.r_inner)/(sum(tubeWall.geometry.dthetas[
        1, :] .* tubeWall.geometry.dzs[1, :])*tubeWall.summary.lambda_effective*tube.nParallel),
    R_tube=if tube.heatTransfer.flagIdeal == 1 then 0 else 1/max(Modelica.Constants.eps, sum({tube.heatTransfer.CFs[i, 1]*tube.heatTransfer.alphas[
        i, 1]*tube.geometry.surfaceAreas[i, 1] for i in 1:tube.nV})*tube.nParallel),
    Q_flow_shell=sum(shell.heatTransfer.heatPorts[:, 1].Q_flow),
    Q_flow_tube=sum(tube.heatTransfer.heatPorts[:, 1].Q_flow),
    Q_flow_tubeWall=sum(tubeWall.port_a1.Q_flow) + sum(tubeWall.port_b1.Q_flow)) "Convenience quantities for analysis and visualization"
    annotation (Placement(transformation(extent={{80,-100},{100,-80}})));
  parameter Integer nC=0 "# of trace substances transferred through the wall, at most the number in either medium" annotation(Dialog(tab="Trace Mass Transfer"),Evaluate=true);
  parameter Boolean use_TraceMassTransfer_shell=false
    "= true to transfer trace substances between shell fluid and wall"
     annotation (Dialog(tab="Trace Mass Transfer",group="Shell"));
  parameter Boolean use_TraceMassTransfer_tube=false
    "= true to transfer trace substances between tube fluid and wall"
     annotation (Dialog(tab="Trace Mass Transfer",group="Tube"));
  parameter Boolean adiabaticDimsMT[2]={false,false}
    "= true to turn off wall diffusion in direction {radial, axial}"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  replaceable model TraceMassTransfer_shell =
      Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.Ideal constrainedby
    TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.PartialMassTransfer_setC "Shell side trace substance transfer"
     annotation (Dialog(tab="Trace Mass Transfer",group="Shell"), choicesAllMatching=true);
  replaceable model TraceMassTransfer_tube =
      Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.Ideal constrainedby
    TRANSFORM.Fluid.ClosureRelations.MassTransfer.Models.DistributedPipe_TraceMass_1D_MultiTransferSurface.PartialMassTransfer_setC "Tube side trace substance transfer"
    annotation (Dialog(tab="Trace Mass Transfer",group="Tube"), choicesAllMatching=true);
  replaceable model InternalTraceGen_shell =
      Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.GenericTraceGeneration constrainedby
    TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.PartialInternalTraceGeneration "Shell side internal trace substance generation"
     annotation (Dialog(tab="Trace Mass Transfer",group="Shell"), choicesAllMatching=true);
  replaceable model InternalTraceGen_tube =
      Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.GenericTraceGeneration constrainedby
    TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.PartialInternalTraceGeneration "Tube side internal trace substance generation"
    annotation (Dialog(tab="Trace Mass Transfer",group="Tube"), choicesAllMatching=true);
  parameter SI.Concentration Cs_start_wall[geometry.nR,geometry.nV,nC]=linspaceRepeat_1D_multi(Cs_start_wall_tubeSide,if counterCurrent then Modelica.Math.Matrices.flipUpDown(Cs_start_wall_shellSide) else Cs_start_wall_shellSide,geometry.nR) "Tube wall concentration"
    annotation (Dialog(tab="Wall Initialization", group="Start Value: Concentration"));
  parameter SI.Concentration Cs_start_wall_tubeSide[geometry.nV,nC]={{tube.Cs_start[
      i, tube.traceMassTransfer.iC[j]]*Medium_tube.density_phX(
      ps_start_tube[i],
      hs_start_tube[i],
      Xs_start_tube[i, :])/tube.traceMassTransfer.MMs[j] for j in 1:nC} for i in
          1:geometry.nV} "Tube side wall concentration" annotation (Dialog(tab=
          "Wall Initialization", group="Start Value: Concentration"));
  parameter SI.Concentration Cs_start_wall_shellSide[geometry.nV,nC]={{shell.Cs_start[
      i, shell.traceMassTransfer.iC[j]]*Medium_shell.density_phX(
      ps_start_shell[i],
      hs_start_shell[i],
      Xs_start_shell[i, :])/shell.traceMassTransfer.MMs[j] for j in 1:nC} for i in
          1:geometry.nV} "Shell side wall concentration" annotation (Dialog(tab=
         "Wall Initialization", group="Start Value: Concentration"));
  replaceable model InternalMassModel_wall =
      TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.GenericMassGeneration
    constrainedby TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_2.PartialInternalMassGeneration
    "Wall internal trace substance generation" annotation (Dialog(tab="Trace Mass Transfer",group="Wall"),
      choicesAllMatching=true);
  replaceable model DiffusionCoeff_wall =
      TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.GenericCoefficient
    constrainedby TRANSFORM.Media.ClosureModels.MassDiffusionCoefficient.Models.PartialMassDiffusionCoefficient
    "Diffusion coefficient in the wall" annotation (Dialog(tab="Trace Mass Transfer",group="Wall"),
      choicesAllMatching=true);
  parameter Real nb_wall_shellSide[geometry.nV,nC]=fill(
      1,
      geometry.nV,
      nC) "Exponent on the wall concentration over Kb, e.g. 2 for Sievert's law"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  input Real Ka_shellSide[geometry.nV,nC]=fill(
      1,
      geometry.nV,
      nC) "Fluid side solubility coefficient, e.g. Henry's law"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  input Real Kb_wall_shellSide[geometry.nV,nC]=fill(
      1,
      geometry.nV,
      nC) "Wall side solubility coefficient, e.g. Sievert's law"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  parameter Real nb_wall_tubeSide[geometry.nV,nC]=fill(
      1,
      geometry.nV,
      nC) "Exponent on the wall concentration over Kb, e.g. 2 for Sievert's law"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  input Real Ka_tubeSide[geometry.nV,nC]=fill(
      1,
      geometry.nV,
      nC) "Fluid side solubility coefficient, e.g. Henry's law"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  input Real Kb_wall_tubeSide[geometry.nV,nC]=fill(
      1,
      geometry.nV,
      nC) "Wall side solubility coefficient, e.g. Sievert's law"
    annotation (Dialog(tab="Trace Mass Transfer",group="Wall"));
  HeatAndMassTransfer.BoundaryConditions.Mass.CounterFlow counterFlowM(
    nC=nC,
    counterCurrent=counterCurrent,
    n=geometry.nV) if use_TraceMassTransfer_shell "Pairs the wall with the shell volumes for the trace substances" annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-20,18})));
  HeatAndMassTransfer.BoundaryConditions.Heat.CounterFlow counterFlow(
      counterCurrent=counterCurrent, n=geometry.nV) if use_HeatTransfer_shell "Pairs the wall with the shell volumes in reverse or the same order" annotation (
      Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={0,18})));
  HeatAndMassTransfer.BoundaryConditions.Mass.AdiabaticMass adiabaticM_shellSide[geometry.nV](
     each nC=nC)             if not use_TraceMassTransfer_shell "No trace substance flow between shell fluid and wall"
    annotation (Placement(transformation(extent={{-60,-8},{-40,12}})));
  HeatAndMassTransfer.BoundaryConditions.Mass.AdiabaticMass adiabaticM_a[
    geometry.nR](each nC=nC) "No trace substance flow through the wall end at tube volume 1"
    annotation (Placement(transformation(extent={{-60,-26},{-40,-6}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_shellSide[geometry.nV]
                                                                    if not use_HeatTransfer_shell "No heat flow between shell fluid and wall"
    annotation (Placement(transformation(extent={{60,-8},{40,12}})));
  HeatAndMassTransfer.BoundaryConditions.Mass.AdiabaticMass adiabaticM_b[
    geometry.nR](each nC=nC) "No trace substance flow through the wall end at tube volume nV"
    annotation (Placement(transformation(extent={{60,-26},{40,-6}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_b[geometry.nR] "No heat flow through the wall end at tube volume nV"
    annotation (Placement(transformation(extent={{60,-44},{40,-24}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_a[geometry.nR] "No heat flow through the wall end at tube volume 1"
    annotation (Placement(transformation(extent={{-60,-44},{-40,-24}})));
  HeatAndMassTransfer.BoundaryConditions.Mass.AdiabaticMass adiabaticM_tubeSide[geometry.nV](
     each nC=nC) if not use_TraceMassTransfer_tube "No trace substance flow between tube fluid and wall"
    annotation (Placement(transformation(extent={{-60,-62},{-40,-42}})));
  HeatAndMassTransfer.BoundaryConditions.Heat.Adiabatic adiabatic_tubeSide[geometry.nV]
                                                                    if not use_HeatTransfer_tube "No heat flow between tube fluid and wall"
    annotation (Placement(transformation(extent={{60,-62},{40,-42}})));
  HeatAndMassTransfer.Resistances.Mass.SolubilityInterface interfaceM_tubeSide[geometry.nV](
    each nC=nC,
    nb=nb_wall_tubeSide,
    Ka=Ka_tubeSide,
    Kb=Kb_wall_tubeSide)
           if use_TraceMassTransfer_tube "Concentration step between tube fluid and wall" annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=90,
        origin={-4,-62})));
  HeatAndMassTransfer.Resistances.Mass.SolubilityInterface interfaceM_shellSide[geometry.nV](
    each nC=nC,
    nb=nb_wall_shellSide,
    Ka=Ka_shellSide,
    Kb=Kb_wall_shellSide) if use_TraceMassTransfer_shell "Concentration step between shell fluid and wall" annotation (Placement(
        transformation(
        extent={{10,-10},{-10,10}},
        rotation=90,
        origin={-4,-10})));
  // Visualization
  parameter Boolean showName=true "= true to show the component name on the icon" annotation (Dialog(tab="Visualization"));
  extends TRANSFORM.Utilities.Visualizers.IconColorMap(showColors=systemTF.showColors, val_min=systemTF.val_min,val_max=systemTF.val_max, val=shell.summary.T_effective);
  input Real val_tube = tube.summary.T_effective "Color map input variable" annotation(Dialog(tab="Visualization",group="Color Coding",enable=showColors));
  Real dynColor_tube[3] = TRANSFORM.Utilities.Visualizers.Functions.scalarToColor(val_tube, val_min, val_max, colorMapData_)
    "Color of the tube side, computed as dynColor";

  parameter SI.Density ds_reference[geometry.nR,geometry.nV]=fill(
      Material_wall.density(Material_wall.setState_T(Material_wall.T_reference)),
      geometry.nR,
      geometry.nV)
    "Density of the wall at the size its geometry gives, which sets the mass of its volumes"
    annotation (Dialog(tab="Advanced", group="Wall"));
  parameter Boolean use_nCs_scaled=false
    "= true to scale the concentration states of the wall by C_nominal_wall"
    annotation (Dialog(tab="Advanced", group="Wall"));
  parameter SItf.NonDim C_nominal_wall[nC]=fill(1e-6, nC)
    "Nominal wall concentration that scales the states [mol/m3]"
    annotation (Dialog(tab="Advanced", group="Wall"));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_addShell[geometry.nV,
    geometry.nSurfaces_shell - 1]
    if geometry.nSurfaces_shell > 1 and use_HeatTransfer_shell
    "Heat ports of the further shell side surfaces, e.g. the shell wall" annotation (Placement(
        transformation(extent={{-10,70},{10,90}}), iconTransformation(extent={{
            -10,70},{10,90}})));
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_addTube[geometry.nV,
    geometry.nSurfaces_tube - 1]
    if geometry.nSurfaces_tube > 1 and use_HeatTransfer_tube
    "Heat ports of the further tube side surfaces" annotation (Placement(
        transformation(extent={{-10,-110},{10,-90}}), iconTransformation(extent
          ={{-10,-10},{10,10}})));
  HeatAndMassTransfer.Interfaces.MolePort_Flow massPorts_addTube1[geometry.nV,
    geometry.nSurfaces_tube - 1](each nC=nC)
    if geometry.nSurfaces_tube > 1 and use_TraceMassTransfer_tube
    "Trace substance ports of the further tube side surfaces" annotation (Placement(
        transformation(extent={{-40,-110},{-20,-90}}), iconTransformation(
          extent={{-10,-10},{10,10}})));
  HeatAndMassTransfer.Interfaces.MolePort_Flow massPorts_addShell1[geometry.nV,
    geometry.nSurfaces_shell - 1](each nC=nC)
    if geometry.nSurfaces_shell > 1 and use_TraceMassTransfer_shell
    "Trace substance ports of the further shell side surfaces" annotation (Placement(
        transformation(extent={{20,70},{40,90}}), iconTransformation(extent={{
            -10,70},{10,90}})));
equation
  //    SI.TemperatureDifference DT_lm "Log mean temperature difference";
  //    SI.ThermalConductance UA "Overall heat transfer conductance";
  //
  //    SI.CoefficientOfHeatTransfer U_shell "Overall heat transfer coefficient - shell side";
  //    SI.CoefficientOfHeatTransfer U_tube "Overall heat transfer coefficient - tube side";
  //
  //    SI.CoefficientOfHeatTransfer alphaAvg_shell "Average shell side heat transfer coefficient";
  //    SI.ThermalResistance R_shell;
  //
  //    SI.CoefficientOfHeatTransfer alphaAvg_tube;
  //    SI.ThermalResistance R_tube;
  //   alphaAvg_shell = sum(shell.heatTransfer.alphas)/geometry.nV;
  //   R_shell = 1/(alphaAvg_shell*sum(shell.surfaceAreas));
  //
  //   alphaAvg_tube = sum(tube.heatTransfer.alphas)/geometry.nV;
  //   R_tube = 1/(alphaAvg_tube*sum(tube.surfaceAreas));
  //
  //   DT_lm = SMR160.Models.Fluid.HeatExchangers.Utilities.Functions.LMTD(
  //             T_hi=shell.mediums[1].T,
  //             T_ho=shell.mediums[geometry.nV].T,
  //             T_ci=tube.mediums[1].T,
  //             T_co=tube.mediums[geometry.nV].T,
  //             counterCurrent=counterCurrent);
  //
  //   UA = SMR160.Models.Fluid.HeatExchangers.Utilities.Functions.UA(
  //             n=3,
  //             isSeries={true,true,true},
  //             R=[R_tube; 1e-6; R_shell]);
  //
  //   U_shell = UA/sum(shell.surfaceAreas);
  //   U_tube = UA/sum(tube.surfaceAreas);
  connect(shell.port_a, port_a_shell) annotation (Line(
      points={{10,46},{70,46},{100,46}},
      color={0,127,255},
      thickness=0.5));
  connect(port_b_shell, shell.port_b)
    annotation (Line(points={{-100,46},{-55,46},{-10,46}}, color={0,127,255}));
  connect(port_a_tube, tube.port_a) annotation (Line(points={{-100,0},{-60,0},{-60,
          -80},{-10,-80}}, color={0,127,255}));
  connect(tube.port_b, port_b_tube) annotation (Line(points={{10,-80},{60,-80},{
          60,0},{100,0}}, color={0,127,255}));
  connect(tube.heatPorts[:, 1], tubeWall.port_a1)
    annotation (Line(points={{0,-75},{0,-44}}, color={191,0,0}));
  connect(counterFlow.port_b, shell.heatPorts[:, 1])
    annotation (Line(points={{0,28},{0,41}}, color={191,0,0}));
  connect(counterFlow.port_a, tubeWall.port_b1)
    annotation (Line(points={{0,8},{0,-24}}, color={191,0,0}));
  connect(adiabatic_shellSide.port, tubeWall.port_b1)
    annotation (Line(points={{40,2},{0,2},{0,-24}}, color={191,0,0}));
  connect(adiabaticM_a.port, tubeWall.portM_a2) annotation (Line(points={{-40,-16},
          {-24,-16},{-24,-30},{-9.8,-30}}, color={0,140,72}));
  connect(adiabaticM_b.port, tubeWall.portM_b2) annotation (Line(points={{40,-16},
          {26,-16},{26,-30},{10,-30}}, color={0,140,72}));
  connect(interfaceM_tubeSide.port_b, tubeWall.portM_a1)
    annotation (Line(points={{-4,-55},{-4,-44}}, color={0,140,72}));
  connect(adiabaticM_tubeSide.port, tubeWall.portM_a1)
    annotation (Line(points={{-40,-52},{-4,-52},{-4,-44}}, color={0,140,72}));
  connect(adiabatic_tubeSide.port, tubeWall.port_a1)
    annotation (Line(points={{40,-52},{0,-52},{0,-75}}, color={191,0,0}));
  connect(adiabatic_a.port, tubeWall.port_a2)
    annotation (Line(points={{-40,-34},{-10,-34}}, color={191,0,0}));
  connect(adiabatic_b.port, tubeWall.port_b2)
    annotation (Line(points={{40,-34},{10,-34}}, color={191,0,0}));
  connect(counterFlowM.port_a, interfaceM_shellSide.port_a) annotation (Line(
        points={{-20,8},{-20,0},{-4,0},{-4,-3}}, color={0,140,72}));
  connect(interfaceM_shellSide.port_b, tubeWall.portM_b1)
    annotation (Line(points={{-4,-17},{-4,-24}}, color={0,140,72}));
  connect(adiabaticM_shellSide.port, tubeWall.portM_b1) annotation (Line(points=
         {{-40,2},{-22,2},{-22,-20},{-4,-20},{-4,-24}}, color={0,140,72}));
//   for i in 1:geometry.nV loop
//     for j in 1:nC loop
//       connect(counterFlowM[i].port_b[j], shell.massPorts[iC_shell[i], 1]);
//       connect(interfaceM_inner[i].port_a[j], tube.massPorts[iC_tube[i], 1]);
//     end for;
//   end for;
  connect(counterFlowM.port_b, shell.massPorts[:, 1]) annotation (Line(points={{
          -20,28},{-20,34},{4,34},{4,41}}, color={0,140,72}));
  connect(interfaceM_tubeSide.port_a, tube.massPorts[:, 1])
    annotation (Line(points={{-4,-69},{-4,-75}}, color={0,140,72}));
  connect(heatPorts_addShell, shell.heatPorts[:, 2:geometry.nSurfaces_shell])
    annotation (Line(points={{0,80},{0,41}}, color={191,0,0}));
  connect(heatPorts_addTube, tube.heatPorts[:, 2:geometry.nSurfaces_tube])
    annotation (Line(points={{0,-100},{0,-75}}, color={191,0,0}));
  connect(massPorts_addShell1, shell.massPorts[:, 2:geometry.nSurfaces_shell])
    annotation (Line(points={{30,80},{30,41},{4,41}}, color={0,140,72}));
  connect(massPorts_addTube1, tube.massPorts[:, 2:geometry.nSurfaces_tube])
    annotation (Line(points={{-30,-100},{-30,-75},{-4,-75}}, color={0,140,72}));
  annotation (
    defaultComponentName="STHX",
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,
            100}})),
    Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{100,100}}),
        graphics={
        Ellipse(
          extent={{10,28.5},{-10,-28.5}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_b_shell,
          origin={-100,45.5},
          rotation=360),
        Ellipse(
          extent={{10,28.5},{-10,-28.5}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_a_shell,
          origin={100,45.5},
          rotation=0),
        Rectangle(
          extent={{-90,2},{90,-2}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Forward,
          origin={0,-28},
          rotation=360),
        Rectangle(
          extent={{-90,16},{90,-16}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,63,125},
          origin={0,46},
          rotation=360),
        Rectangle(
          extent={{-90,26},{90,-26}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,128,255},
          origin={0,0},
          rotation=360),
        Rectangle(
          extent={{-90,16},{90,-16}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,63,125},
          origin={0,-46},
          rotation=360),
        Rectangle(
          extent={{-90,2},{90,-2}},
          lineColor={0,0,0},
          fillColor={95,95,95},
          fillPattern=FillPattern.Forward,
          origin={0,28},
          rotation=360),
        Polygon(
          points={{-6,12},{20,0},{-6,-10},{-6,12}},
          lineColor={0,128,255},
          smooth=Smooth.None,
          fillColor={0,63,255},
          fillPattern=FillPattern.Solid,
          origin={38,0},
          rotation=360),
        Line(
          points={{45,0},{-45,0}},
          color={0,63,255},
          smooth=Smooth.None,
          origin={-13,0},
          rotation=360),
        Polygon(
          points={{6,11},{-20,-1},{6,-11},{6,11}},
          lineColor={0,128,255},
          smooth=Smooth.None,
          fillColor={0,128,255},
          fillPattern=FillPattern.Solid,
          origin={-40,46},
          rotation=360),
        Line(
          points={{45,0},{-45,0}},
          color={0,128,255},
          smooth=Smooth.None,
          origin={11,45},
          rotation=360),
        Line(
          points={{45,0},{-45,0}},
          color={0,128,255},
          smooth=Smooth.None,
          origin={11,-47},
          rotation=360),
        Ellipse(
          extent={{10,28.5},{-10,-28.5}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_a_tube,
          origin={-100,-0.5},
          rotation=0),
        Polygon(
          points={{6,11},{-20,-1},{6,-11},{6,11}},
          lineColor={0,128,255},
          smooth=Smooth.None,
          fillColor={0,128,255},
          fillPattern=FillPattern.Solid,
          origin={-40,-46},
          rotation=360),
        Ellipse(
          extent={{10,28.5},{-10,-28.5}},
          lineColor={0,127,255},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          visible=exposeState_b_tube,
          origin={100,-0.5},
          rotation=360),
        Text(
          extent={{-149,-68},{151,-108}},
          textColor={0,0,255},
          textString="%name",
          visible=DynamicSelect(true,showName))}),
    Documentation(info="<html>
<p>A <a href=\"modelica://TRANSFORM.HeatExchangers.GenericDistributed_HX\">GenericDistributed_HX</a> in which trace substances also pass from one fluid to the other by diffusion through the tube wall. The notes there on the wall shape, the flow arrangement, the start of the wall, <code>nParallel</code> and the shell wall hold here too.</p>
<h4>Use</h4>
<ul>
<li>Set <code>use_TraceMassTransfer_shell</code> and <code>use_TraceMassTransfer_tube</code> to true: by default no trace substance passes to the wall.</li>
<li>Set <code>nC</code> and give both transfer models a list <code>iC</code> of <code>nC</code> substances. Entry j of the two lists is the same substance in the wall, so both must have the same order.</li>
<li>The wall counts a substance in moles, the fluids carry it per mass of fluid. Set <code>MMs</code> in both transfer models to convert between them.</li>
<li><code>traceDynamics[3]</code>, for the substances in the wall, follows <code>energyDynamics[3]</code>. Set it too if the wall is to start in balance for heat but with <code>Cs_start_wall</code> for the substances.</li>
<li><code>Ka</code>, <code>Kb</code> and <code>nb</code> of each side set the step in concentration between fluid and wall, as explained on <a href=\"modelica://TRANSFORM.HeatAndMassTransfer.Resistances.Mass.SolubilityInterface\">SolubilityInterface</a>. Without them the concentration is the same on both sides.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/HeatExchangers/GenericDistributed_HX_withMass.html\">Heat exchanger divided along its length</a> (web page).</p>
</html>"));
end GenericDistributed_HX_withMass;
