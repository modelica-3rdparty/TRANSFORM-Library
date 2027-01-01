within TRANSFORM.Nuclear.CoreSubchannels;
model Regions_3
  "Core channel model with point kinetics, fuel, gap and cladding"
  import TRANSFORM;
  import TRANSFORM.Math.linspace_1D;
  import TRANSFORM.Math.linspaceRepeat_1D;
  import TRANSFORM.Fluid.Types.LumpedLocation;
  import Modelica.Fluid.Types.Dynamics;
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow port_a(redeclare package Medium = Medium,m_flow(min=if allowFlowReversal then -Modelica.Constants.inf else 0)) "Fluid port a (design inlet)" annotation (Placement(
        transformation(extent={{-110,-10},{-90,10}}), iconTransformation(extent={{-110,-10},{-90,
            10}})));
  TRANSFORM.Fluid.Interfaces.FluidPort_Flow    port_b(redeclare package Medium = Medium,m_flow(max=if allowFlowReversal then +Modelica.Constants.inf else 0)) "Fluid port b (design outlet)" annotation (
      Placement(transformation(extent={{90,-10},{110,10}}), iconTransformation(extent={{90,-10},
            {110,10}})));
  parameter Real nParallel=1 "# of parallel coolant channels";
  replaceable package Medium = Modelica.Media.Interfaces.PartialMedium
    "Coolant medium" annotation (choicesAllMatching=true);
  replaceable package Material_1 =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy "Region 1 material"
      annotation (choicesAllMatching=true);
  replaceable package Material_2 =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy "Region 2 material"
      annotation (choicesAllMatching=true);
  replaceable package Material_3 =
      TRANSFORM.Media.Interfaces.Solids.PartialAlloy "Region 3 material"
    annotation (choicesAllMatching=true);
  replaceable model Geometry =
      ClosureRelations.Geometry.Models.CoreSubchannels.Generic
    constrainedby ClosureRelations.Geometry.Models.CoreSubchannels.Generic
    "Shape and dimensions" annotation (Dialog(group="Geometry"),choicesAllMatching=true);
  Geometry geometry(final nRegions=3) "Shape and dimensions"
    annotation (Placement(transformation(extent={{-78,82},{-62,98}})));
  replaceable model FlowModel =
      TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_Developed_2Region_NumStable
    constrainedby TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.PartialDistributedStaggeredFlow
    "Coolant pressure loss and momentum balance"
    annotation (choicesAllMatching=true, Dialog(group="Pressure Loss"));
  replaceable model HeatTransfer =
      TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.Ideal
    constrainedby
    TRANSFORM.Fluid.ClosureRelations.HeatTransfer.Models.DistributedPipe_1D_MultiTransferSurface.PartialHeatTransfer_setT
    "Heat transfer between coolant and pin" annotation (choicesAllMatching=true,
      Dialog(group="Heat Transfer"));
  /* Kinetics */
  parameter SI.Power Q_nominal=1e6
    "Total nominal reactor power (fission + decay)";
  parameter Boolean specifyPower=false
    "= true to specify the fission power, false to solve for it";
  parameter SItf.NonDim SF_start_power[geometry.nV]=fill(1/geometry.nV,
      geometry.nV) "Fraction of the power in each axial volume, sum = 1";
  replaceable record Data_PG =
      ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.PartialPrecursorGroup "Precursor group data"
    annotation (choicesAllMatching=true,Dialog(tab="Kinetics",group="Neutron Kinetics"));
  replaceable record Data_DH = ReactorKinetics.Data.DecayHeat.decayHeat_0 constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat.PartialDecayHeat_powerBased "Decay heat data"
    annotation (choicesAllMatching=true,Dialog(tab="Kinetics",group="Decay-Heat"));
  replaceable record Data_FP =
      ReactorKinetics.Data.FissionProducts.fissionProducts_0 constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.PartialFissionProduct "Fission product data"                                                                        annotation (
     choicesAllMatching=true,Dialog(tab="Kinetics",group="Fission Products"));
  parameter SI.Area sigmasA_add_start[Medium.nC]=fill(0, Medium.nC)
    "Microscopic absorption cross-section" annotation(Dialog(tab="Kinetics",group="Fluid Trace Substances"));
  input SI.Power Q_fission_input=Q_nominal
    "Fission power if specifyPower" annotation (Dialog(group="Input"));
  input SI.Power Q_external=0
    "Power from external source of neutrons" annotation (Dialog(group="Input"));
  input SItf.NonDim rho_input=0
    "Reactivity from outside, e.g., control rods" annotation (Dialog(group="Input"));
  parameter SI.Area dsigmasA_add[Medium.nC]=fill(0, Medium.nC)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(tab="Parameter Change",group="Input: Fluid Trace Substances"));
  parameter SI.Time Lambda_start=1e-5 "Prompt neutron generation time"
    annotation (Dialog(tab="Kinetics",group="Neutron Kinetics"));
  parameter Boolean use_history=false "= true to start precursors and decay heat from a power history"
                                                                      annotation (Dialog(tab="Kinetics",group="Decay-Heat"));
  parameter Real history[:,2]=fill(
      0,
      0,
      2) "Power history up to the start of the run, rows of {time in s, power in W}" annotation (Dialog(tab="Kinetics",group="Decay-Heat",enable = use_history));
  parameter Boolean includeDH=false
    "= true if the power history includes decay heat" annotation (Dialog(tab="Kinetics",group="Decay-Heat",enable = use_history));
  parameter SI.Power Q_fission_start=Q_nominal/(1 + sum(kinetics.efs_dh_start))
    "Initial fission power" annotation (Dialog(tab="Kinetics",group="Neutron Kinetics"));
  parameter SI.Power Cs_pg_start[kinetics.nC]={kinetics.betas_start[j]/(kinetics.lambdas_start[
      j]*Lambda_start)*Q_fission_start for j in 1:kinetics.nC}
    "Initial precursor amounts expressed as power" annotation (Dialog(tab="Kinetics",group="Neutron Kinetics"));
  parameter SI.Energy Es_start[kinetics.nDH]={Q_fission_start*kinetics.efs_dh_start[
      j]/kinetics.lambdas_dh_start[j] for j in 1:kinetics.nDH}
    "Initial decay heat energy of each group"
    annotation (Dialog(tab="Kinetics", group="Decay-Heat"));
  parameter SI.Time t_operation(min=0)=Modelica.Constants.inf
    "Time of operation at Q_fission_start before the run, beginning with fresh fuel, for the default of mCs_fp_start; by default endless"
    annotation (Dialog(tab="Kinetics", group="Fission Products"));
  parameter SItf.ExtraPropertyExtrinsic mCs_fp_start[kinetics.nFP]=
      TRANSFORM.Nuclear.ReactorKinetics.Functions.Initial_FissionProducts(
      kinetics.fissionProducts.nC,
      kinetics.fissionProducts.nFS,
      kinetics.fissionProducts.nT,
      kinetics.fissionProducts.parents,
      kinetics.fissionSources_start,
      kinetics.fissionProducts.fissionTypes_start,
      kinetics.fissionProducts.w_f_start,
      kinetics.fissionProducts.SigmaF_start,
      kinetics.fissionProducts.sigmasA_start,
      kinetics.fissionProducts.fissionYields_start,
      kinetics.fissionProducts.lambdas_start,
      fill(1e10, kinetics.fissionProducts.nC),
      kinetics.fissionProducts.Q_fission_start,
      kinetics.fissionProducts.V_start,
      t_operation)
    "Initial # of atoms of each fission product in the fuel volume"
    annotation (Dialog(tab="Kinetics", group="Fission Products"));
  input SItf.InverseTime dlambdas[kinetics.nC]=fill(0, kinetics.nC)
    "Change in decay constants for each precursor group" annotation(Dialog(tab="Parameter Change",group="Input: Neutron Kinetics"));
  input SItf.NonDim dalphas[kinetics.nC]=fill(0, kinetics.nC)
    "Change in normalized precursor fractions" annotation(Dialog(tab="Parameter Change",group="Input: Neutron Kinetics"));
  input SItf.NonDim dBeta=0
    "Change in effective delayed neutron fraction" annotation(Dialog(tab="Parameter Change",group="Input: Neutron Kinetics"));
  input SI.Time dLambda=0 "Change in prompt neutron generation time" annotation(Dialog(tab="Parameter Change",group="Input: Neutron Kinetics"));
  input SItf.InverseTime dlambdas_dh[kinetics.nDH]=fill(0, kinetics.nDH)
    "Change in decay constant of each decay heat group" annotation(Dialog(tab="Parameter Change",group="Input: Decay-Heat"));
  input SItf.NonDim defs_dh[kinetics.nDH]=fill(0, kinetics.nDH)
    "Change in fraction of fission power into each decay heat group" annotation(Dialog(tab="Parameter Change",group="Input: Decay-Heat"));
  input SItf.TempFeedbackCoeff alpha_fuel=-2.5e-5
    "Fuel temperature feedback coefficient"
    annotation (Dialog(tab="Kinetics", group="Reactivity Feedback"));
  input SItf.TempFeedbackCoeff alpha_coolant=-20e-5
    "Coolant temperature feedback coefficient"
    annotation (Dialog(tab="Kinetics", group="Reactivity Feedback"));
  parameter SI.Temperature Teffref_fuel "Average fuel temperature at zero fuel feedback"
                                 annotation (Dialog(tab="Kinetics", group="Reactivity Feedback"));
  parameter SI.Temperature Teffref_coolant "Average coolant temperature at zero coolant feedback"
                                    annotation (Dialog(tab="Kinetics", group="Reactivity Feedback"));
  parameter SItf.NonDim fissionSources_start[kinetics.nFS]=fill(1/kinetics.nFS,
      kinetics.nFS) "Fraction of fissions in each fissile source, sum = 1" annotation(Dialog(tab="Kinetics",group="Fission Products"));
  parameter SItf.NonDim fissionTypes_start[kinetics.nFS,kinetics.nT]=fill(
      1/kinetics.nT,
      kinetics.nFS,
      kinetics.nT)
    "Fraction of each fission type per source, sum(row) = 1" annotation(Dialog(tab="Kinetics",group="Fission Products"));
  parameter SItf.NonDim nu_bar_start=2.4 "Neutrons per fission" annotation(Dialog(tab="Kinetics",group="Fission Products"));
  parameter SI.Energy w_f_start=200e6*1.6022e-19 "Energy released per fission" annotation(Dialog(tab="Kinetics",group="Fission Products"));
  parameter SI.MacroscopicCrossSection SigmaF_start=1
    "Macroscopic fission cross-section of fissile material" annotation(Dialog(tab="Kinetics",group="Fission Products"));
  input SItf.NonDim dfissionSources[kinetics.nFS]=fill(0, kinetics.nFS)
    "Change in fraction of fissions in each fissile source" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input SItf.NonDim dfissionTypes[kinetics.nFS,kinetics.nT]=fill(
      0,
      kinetics.nFS,
      kinetics.nT)
    "Change in fraction of each fission type per source" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input SItf.NonDim dnu_bar=0 "Change in neutrons per fission" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input SI.Energy dw_f=0 "Change in energy released per fission" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input SI.MacroscopicCrossSection dSigmaF=0
    "Change in macroscopic fission cross-section of fissile material" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input SI.Area dsigmasA[kinetics.nFP]=fill(0, kinetics.nFP)
    "Change in microscopic absorption cross-section" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input Real dfissionYields[kinetics.nFP,kinetics.nFS,kinetics.nT]=fill(
      0,
      kinetics.nFP,
      kinetics.nFS,
      kinetics.nT)
    "Change in # of product atoms per fission, by source and type" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  input SItf.InverseTime dlambdas_FP[kinetics.nFP]=fill(0, kinetics.nFP)
    "Change in decay constants for each fission product" annotation(Dialog(tab="Parameter Change",group="Input: Fission Products"));
  // Fuel Initialization
  parameter SI.Temperature T_start_1=Material_1.T_default "Fuel temperature"
    annotation (Dialog(tab="Fuel Element Initialization",group="Reference Temperatures for Start Values"));
  parameter SI.Temperature T_start_2=Material_2.T_default "Gap temperature"
    annotation (Dialog(tab="Fuel Element Initialization",group="Reference Temperatures for Start Values"));
  parameter SI.Temperature T_start_3=Material_3.T_default
    "Cladding temperature"
    annotation (Dialog(tab="Fuel Element Initialization",group="Reference Temperatures for Start Values"));
  parameter SI.Temperature Ts_start_1[geometry.nRs[1],geometry.nV]=fill(
      T_start_1,
      geometry.nRs[1],
      geometry.nV) "Fuel temperatures"     annotation (Dialog(tab="Fuel Element Initialization",
        group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_2[geometry.nRs[2],geometry.nV]=[{Ts_start_1
      [end, :]}; fill(
      T_start_2,
      geometry.nRs[2] - 1,
      geometry.nV)] "Gap temperatures" annotation (Dialog(tab="Fuel Element Initialization",
        group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start_3[geometry.nRs[3],geometry.nV]=[{
      Ts_start_2[end, :]}; fill(
      T_start_3,
      geometry.nRs[3] - 1,
      geometry.nV)] "Cladding temperatures" annotation (Dialog(tab="Fuel Element Initialization",
        group="Start Value: Temperature"));
      // Coolant Initialization
  parameter SI.AbsolutePressure[geometry.nV] ps_start=linspace_1D(
      p_a_start,
      p_b_start,
      geometry.nV) "Pressure in each volume" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_a_start=Medium.p_default
    "Pressure at port a" annotation (Dialog(tab="Coolant Initialization", group="Start Value: Absolute Pressure"));
  parameter SI.AbsolutePressure p_b_start=p_a_start + (if m_flow_a_start > 0 then -1e3 elseif m_flow_a_start < 0 then 1e3 else 0)
    "Pressure at port b" annotation (Dialog(tab="Coolant Initialization", group="Start Value: Absolute Pressure"));
  parameter Boolean use_Ts_start=true
    "= true to start from temperatures, false from enthalpies" annotation (Evaluate=true, Dialog(
        tab="Coolant Initialization", group="Start Value: Temperature"));
  parameter SI.Temperature Ts_start[geometry.nV]=linspace_1D(
      T_a_start,
      T_b_start,
      geometry.nV) "Temperature in each volume" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start));
  parameter SI.Temperature T_a_start=Medium.T_default
    "Temperature at port a" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start));
  parameter SI.Temperature T_b_start=T_a_start
    "Temperature at port b" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Temperature",
      enable=use_Ts_start));
  parameter SI.SpecificEnthalpy[geometry.nV] hs_start=if not
      use_Ts_start then linspace_1D(
      h_a_start,
      h_b_start,
      geometry.nV) else {Medium.specificEnthalpy_pTX(
      ps_start[i],
      Ts_start[i],
      Xs_start[i, 1:Medium.nX]) for i in 1:geometry.nV}
    "Specific enthalpy in each volume" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start));
  parameter SI.SpecificEnthalpy h_a_start=Medium.specificEnthalpy_pTX(
      p_a_start,
      T_a_start,
      X_a_start) "Specific enthalpy at port a" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start));
  parameter SI.SpecificEnthalpy h_b_start=Medium.specificEnthalpy_pTX(
      p_b_start,
      T_b_start,
      X_b_start) "Specific enthalpy at port b" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Specific Enthalpy",
      enable=not use_Ts_start));
  parameter SI.MassFraction Xs_start[geometry.nV,Medium.nX]=
      linspaceRepeat_1D(
      X_a_start,
      X_b_start,
      geometry.nV) "Mass fraction in each volume" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Species Mass Fraction",
      enable=Medium.nXi > 0));
  parameter SI.MassFraction X_a_start[Medium.nX]=Medium.X_default
    "Mass fraction at port a" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Species Mass Fraction"));
  parameter SI.MassFraction X_b_start[Medium.nX]=X_a_start
    "Mass fraction at port b" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Species Mass Fraction"));
  parameter SItf.ExtraProperty Cs_start[geometry.nV,Medium.nC]=
      linspaceRepeat_1D(
      C_a_start,
      C_b_start,
      geometry.nV) "Mass-specific value in each volume" annotation (Dialog(
      tab="Coolant Initialization",
      group="Start Value: Trace Substances Mass Fraction",
      enable=Medium.nC > 0));
  parameter SItf.ExtraProperty C_a_start[Medium.nC]=fill(0, Medium.nC)
    "Mass-specific value at port a" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Trace Substances Mass Fraction"));
  parameter SItf.ExtraProperty C_b_start[Medium.nC]=C_a_start
    "Mass-specific value at port b" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Trace Substances Mass Fraction"));
  parameter SI.MassFlowRate[geometry.nV + 1] m_flows_start=linspace(
      m_flow_a_start,
      -m_flow_b_start,
      geometry.nV + 1) "Mass flow rate at each volume boundary" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_a_start=0 "Mass flow rate at port_a"
    annotation (Dialog(tab="Coolant Initialization", group="Start Value: Mass Flow Rate"));
  parameter SI.MassFlowRate m_flow_b_start=-m_flow_a_start
    "Mass flow rate at port_b" annotation (Dialog(tab="Coolant Initialization",
        group="Start Value: Mass Flow Rate"));
  // Advanced
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of energy balances {coolant}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics energyDynamics_fuel=Dynamics.DynamicFreeInitial
    "Formulation of energy balances {fuel}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics massDynamics=energyDynamics
    "Formulation of mass balances {coolant}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=massDynamics
    "Formulation of trace substance balances {coolant}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics momentumDynamics=Dynamics.SteadyState "Formulation of momentum balances {coolant}"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics kineticDynamics=energyDynamics_fuel
    "Formulation of nuclear kinetics balances" annotation (Dialog(tab="Advanced", group="Dynamics: Kinetics"));
  parameter Dynamics precursorDynamics=kineticDynamics
    "Formulation of neutron precursor balances" annotation (Dialog(tab="Advanced", group="Dynamics: Kinetics"));
  parameter Dynamics decayheatDynamics=kineticDynamics
    "Formulation of decay heat balances" annotation (Dialog(tab="Advanced", group="Dynamics: Kinetics"));
  parameter Dynamics fissionProductDynamics=kineticDynamics
    "Formulation of fission product balances" annotation (Dialog(tab="Advanced", group="Dynamics: Kinetics"));
  parameter Boolean allowFlowReversal=true
    "= true to allow flow reversal, false restricts to design direction (port_a -> port_b)"
    annotation (Dialog(tab="Advanced", group="Coolant"));
  parameter Boolean exposeState_a=true
    "= true to define p at port_a, false to define m_flow"
    annotation (Dialog(tab="Advanced", group="Coolant"));
  parameter Boolean exposeState_b=false
    "= true to define p at port_b, false to define m_flow"
    annotation (Dialog(tab="Advanced", group="Coolant"));
  parameter Boolean useLumpedPressure=false
    "= true to lump pressure states together"
    annotation (Dialog(tab="Advanced", group="Coolant"), Evaluate=true);
  parameter LumpedLocation lumpPressureAt=LumpedLocation.port_a
    "Location of pressure for flow calculations" annotation (Dialog(
      tab="Advanced",
      group="Coolant",
      enable=if useLumpedPressure and not exposeState_a and not exposeState_b then true else false), Evaluate=true);
  parameter Boolean useInnerPortProperties=false
    "= true to take port properties for flow models from the volumes"
    annotation (Dialog(tab="Advanced", group="Coolant"), Evaluate=true);
  parameter Boolean use_slipMass=false
    "= true if the volumes hold the mass and energy of phases that move at different speeds, as the flow model has them"
    annotation (Dialog(tab="Advanced", group="Coolant"), Evaluate=true);
  // Visualization
  parameter Boolean showName = true "= true to show the component name on the icon" annotation(Dialog(tab="Visualization"));
  parameter Boolean showDesignFlowDirection = true "= false to hide the flow direction arrow" annotation(Dialog(tab="Visualization"));
  Real SF_mC_add[geometry.nV,Medium.nC] = {{if noEvent(abs(sum(coolantSubchannel.mCs[:, j])) > 0) then coolantSubchannel.mCs[i, j]/sum(coolantSubchannel.mCs[:, j]) else 0 for j in 1:Medium.nC} for i in 1:geometry.nV} "Share of each trace substance in each volume, 0 without the substance";
  Modelica.Blocks.Sources.RealExpression Q_total(y=kinetics.Q_total)
    "Total power (fission + decay)"
    annotation (Placement(transformation(extent={{50,26},{34,36}})));
  TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased kinetics(
    Q_nominal=Q_nominal,
    specifyPower=specifyPower,
    redeclare record Data_DH = Data_DH,
    redeclare record Data_FP = Data_FP,
    nC_add=Medium.nC,
    sigmasA_add_start=sigmasA_add_start,
    redeclare record Data = Data_PG,
    dsigmasA_add=dsigmasA_add,
    Lambda_start=Lambda_start,
    use_history=use_history,
    history=history,
    includeDH=includeDH,
    nFeedback=2,
    dlambdas=dlambdas,
    dalphas=dalphas,
    dBeta=dBeta,
    dLambda=dLambda,
    dlambdas_dh=dlambdas_dh,
    defs_dh=defs_dh,
    fissionSources_start=fissionSources_start,
    fissionTypes_start=fissionTypes_start,
    nu_bar_start=nu_bar_start,
    w_f_start=w_f_start,
    SigmaF_start=SigmaF_start,
    dfissionSources=dfissionSources,
    dfissionTypes=dfissionTypes,
    dnu_bar=dnu_bar,
    dw_f=dw_f,
    dSigmaF=dSigmaF,
    dsigmasA=dsigmasA,
    dfissionYields=dfissionYields,
    dlambdas_FP=dlambdas_FP,
    energyDynamics=kineticDynamics,
    traceDynamics=precursorDynamics,
    decayheatDynamics=decayheatDynamics,
    fissionProductDynamics=fissionProductDynamics,
    t_operation=t_operation,
    Q_fission_input=Q_fission_input,
    Q_external=Q_external,
    rho_input=rho_input,
    alphas_feedback={alpha_fuel,alpha_coolant},
    vals_feedback={fuelModel.region_1.solutionMethod.T_effective,
        coolantSubchannel.summary.T_effective},
    vals_feedback_reference={Teffref_fuel,Teffref_coolant},
    Q_fission_start=Q_fission_start,
    Cs_start=Cs_pg_start,
    Es_start=Es_start,
    V=fuelModel.region_1.solutionMethod.V_total*fuelModel.nParallel,
    mCs_start=mCs_fp_start,
    mCs_add={sum(coolantSubchannel.mCs[:, j])*coolantSubchannel.nParallel for j in
            1:Medium.nC},
    toggle_ReactivityFP=toggle_ReactivityFP) "Reactor kinetics"
    annotation (Placement(transformation(extent={{-10,40},{10,60}})));
  Fluid.Pipes.GenericPipe_MultiTransferSurface
                                       coolantSubchannel(
    use_HeatTransfer=true,
    redeclare package Medium = Medium,
    p_a_start=p_a_start,
    p_b_start=p_b_start,
    nParallel=nParallel,
    massDynamics=massDynamics,
    momentumDynamics=momentumDynamics,
    allowFlowReversal=allowFlowReversal,
    redeclare model FlowModel = FlowModel,
    redeclare model HeatTransfer = HeatTransfer,
    useLumpedPressure=useLumpedPressure,
    use_slipMass=use_slipMass,
    lumpPressureAt=lumpPressureAt,
    useInnerPortProperties=useInnerPortProperties,
    use_Ts_start=use_Ts_start,
    T_a_start=T_a_start,
    T_b_start=T_b_start,
    Ts_start=Ts_start,
    h_a_start=h_a_start,
    h_b_start=h_b_start,
    hs_start=hs_start,
    ps_start=ps_start,
    Ts_wall(start={{fuelModel.Ts_start_3[end, i] for j in 1:coolantSubchannel.heatTransfer.nSurfaces} for i in 1:coolantSubchannel.nV}),
    Xs_start=Xs_start,
    Cs_start=Cs_start,
    X_a_start=X_a_start,
    X_b_start=X_b_start,
    C_a_start=C_a_start,
    C_b_start=C_b_start,
    m_flow_a_start=m_flow_a_start,
    m_flow_b_start=m_flow_b_start,
    m_flows_start=m_flows_start,
    exposeState_a=exposeState_a,
    exposeState_b=exposeState_b,
    energyDynamics=energyDynamics,
    traceDynamics=traceDynamics,
    redeclare model Geometry =
        TRANSFORM.Fluid.ClosureRelations.Geometry.Models.DistributedVolume_1D.StraightPipe (
        nV=geometry.nV,
        dimension=geometry.dimension,
        crossArea=geometry.crossArea,
        perimeter=geometry.perimeter,
        length=geometry.length,
        roughness=geometry.roughness,
        surfaceArea=if use_DuctPort then cat(1, geometry.surfaceArea, {geometry.perimeter_duct*geometry.length}) else geometry.surfaceArea,
        dheight=geometry.dheight,
        nSurfaces=if use_DuctPort then geometry.nSurfaces + 1 else geometry.nSurfaces,
        height_a=geometry.height_a,
        angle=geometry.angle),
    redeclare model InternalTraceGen =
        TRANSFORM.Fluid.ClosureRelations.InternalTraceGeneration.Models.DistributedVolume_Trace_1D.GenericTraceGeneration (
         mC_gens={{SF_mC_add[i, j]*kinetics.fissionProducts.mC_gens_add[j] for
            j in 1:Medium.nC} for i in 1:coolantSubchannel.nV})) "Coolant channel"
                                             annotation (Placement(
        transformation(
        extent={{-15,-13},{15,13}},
        rotation=0,
        origin={0,-14})));
  FuelModels.Regions_3_FD2DCyl fuelModel(
    energyDynamics=energyDynamics_fuel,
    length=geometry.length,
    nParallel=geometry.nPins*nParallel,
    nZ=geometry.nV,
    redeclare package Material_1 = Material_1,
    redeclare package Material_2 = Material_2,
    redeclare package Material_3 = Material_3,
    T_start_1=T_start_1,
    T_start_2=T_start_2,
    T_start_3=T_start_3,
    Ts_start_1=Ts_start_1,
    Ts_start_2=Ts_start_2,
    Ts_start_3=Ts_start_3,
    nR_1=geometry.nRs[1],
    nR_2=geometry.nRs[2],
    nR_3=geometry.nRs[3],
    r_1_outer=geometry.rs_outer[1],
    r_2_outer=geometry.rs_outer[2],
    r_3_outer=geometry.rs_outer[3]) "Fuel pin"
                           annotation (Placement(transformation(
        extent={{-10,-10},{10,10}},
        rotation=-90,
        origin={0,10})));
  Blocks.ShapeFactor shapeFactor(n=geometry.nV, SF_start=SF_start_power) "Split of the power over the axial volumes"
    annotation (Placement(transformation(extent={{24,26},{14,36}})));
  parameter Boolean toggle_ReactivityFP=true
    "= true to include the fission product reactivity"
    annotation (Dialog(tab="Kinetics", group="Fission Products"));
  parameter Boolean use_DuctPort=false "= true to add heat ports at the wall of the duct or channel box"
    annotation (Dialog(tab="Advanced", group="Heat Transfer"), Evaluate=true);
  HeatAndMassTransfer.Interfaces.HeatPort_Flow heatPorts_duct[geometry.nV] if use_DuctPort
    "Heat ports at the wall of the duct, for all parallel channels together"
    annotation (Placement(transformation(extent={{-10,-60},{10,-40}}), iconTransformation(extent={{-10,-60},{10,-40}})));
equation
  assert(not use_DuctPort or geometry.perimeter_duct > 0, "use_DuctPort needs a duct: give perimeter_duct in the geometry");
  connect(heatPorts_duct, coolantSubchannel.heatPorts[:, end])
    annotation (Line(points={{0,-50},{0,-7.5}}, color={191,0,0}));
  connect(port_a, coolantSubchannel.port_a) annotation (Line(points={{-100,0},{-70,
          0},{-40,0},{-40,-14},{-15,-14}}, color={0,127,255}));
  connect(coolantSubchannel.port_b, port_b) annotation (Line(points={{15,-14},{40,
          -14},{40,0},{100,0}}, color={0,127,255}));
  connect(fuelModel.heatPorts_b, coolantSubchannel.heatPorts[:, 1]) annotation (
     Line(points={{0.1,-0.2},{0.1,-4.1},{0,-4.1},{0,-7.5}}, color={127,0,0}));
  connect(shapeFactor.u, Q_total.y)
    annotation (Line(points={{25,31},{33.2,31}}, color={0,0,127}));
  connect(shapeFactor.y, fuelModel.Power_in)
    annotation (Line(points={{13.5,31},{0,31},{0,21}}, color={0,0,127}));
  annotation (defaultComponentName="coreSubchannel",
Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}})),        Icon(coordinateSystem(preserveAspectRatio=false,
          extent={{-100,-100},{100,100}}), graphics={        Ellipse(
          extent={{12,30},{-12,-30}},
          lineColor={191,0,0},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid,
          origin={0,-50},
          rotation=-90,
          visible=DynamicSelect(use_DuctPort, if use_DuctPort then (if coolantSubchannel.heatTransfer.flagIdeal == 1 then true else false) else false)),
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
          visible=exposeState_b),    Rectangle(
          extent={{-100,40},{100,-40}},
          lineColor={0,0,0},
          fillPattern=FillPattern.HorizontalCylinder,
          fillColor={0,127,255}),
        Rectangle(
          extent={{-100,24},{100,-24}},
          lineColor={0,0,0},
          fillColor={255,128,0},
          fillPattern=FillPattern.HorizontalCylinder),
        Ellipse(
          extent={{-65,5},{-55,-5}},
          lineColor={0,0,0},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid),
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
        Line(
          points={{30,40},{30,-40}},
          color={0,0,0},
          pattern=LinePattern.Dash),
        Line(
          points={{-30,40},{-30,-40}},
          color={0,0,0},
          pattern=LinePattern.Dash),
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
          visible=DynamicSelect(true,showDesignFlowDirection))}),
    Documentation(info="<html>
<p>Region 1 is the fuel, region 2 the gap and region 3 the cladding. The gap is a solid layer that only conducts, so give it a material with the effective conductivity of the gap. </p>
<h4>Use</h4>
<ul>
<li>Choose <code>HeatTransfer</code>: with the default, <code>Ideal</code>, the surface of the pin has the temperature of the coolant.</li>
<li>Set the nodes <code>nRs</code> of the geometry: the average fuel temperature for the feedback needs more than the default of 3 in the fuel. In steady fuel of constant conductivity its rise above the surface is too low by 12.5 % with 3 nodes and by 2 % with 6.</li>
<li>For a duct or channel box that takes up or gives off heat, set <code>use_DuctPort</code> and connect a wall to <code>heatPorts_duct</code>, one port for each volume. The ports carry the heat of all parallel channels, on the surface <code>perimeter_duct*length</code> of the geometry. Without them the duct is wetted but passes no heat. With <code>Ideal</code> the ports have the temperature of the coolant, so a wall with a fixed start temperature at its port needs another <code>HeatTransfer</code>.</li>
<li>For how pins, channels and powers are counted, see <a href=\"modelica://TRANSFORM.Nuclear.CoreSubchannels\">CoreSubchannels</a>.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/CoreSubchannels/Regions_3.html\">Reactor core channel with fuel rods and kinetics</a> (web page).</p>
</html>"));
end Regions_3;
