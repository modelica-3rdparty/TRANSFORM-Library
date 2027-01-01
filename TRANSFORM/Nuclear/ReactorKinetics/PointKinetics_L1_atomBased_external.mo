within TRANSFORM.Nuclear.ReactorKinetics;
model PointKinetics_L1_atomBased_external "Point kinetics model for flowing fuel, with external balances"
  import TRANSFORM;
  import TRANSFORM.Types.Dynamics;
  import TRANSFORM.Math.fillArray_1D;
  parameter Integer nV=1 "# of discrete volumes";
  parameter SI.Power Q_nominal=1e6
    "Total nominal reactor power (fission + decay)";
  parameter Boolean specifyPower=false
    "= true to specify the fission power, false to solve for it";
   replaceable record Data =
      TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault
     constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.PartialPrecursorGroup
     "Precursor group data" annotation (choicesAllMatching=true);
   Data data "Precursor group data";
  // Inputs
  input SI.Power Q_fission_input=Q_nominal
    "Fission power if specifyPower"
    annotation (Dialog(group="Inputs", enable=specifyPower));
  input SItf.InverseTime N_external=0
    "Neutrons per second from an external source"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim rho_input=0 "Reactivity from outside, e.g., control rods"
    annotation (Dialog(group="Inputs"));
  input SI.Volume[nV] Vs
    "Size of each volume, parallel components included"
    annotation (Dialog(group="Inputs"));
  input SItf.ExtraPropertyExtrinsic[nV,nC] mCs
    "# of atoms of each precursor group in each volume"
    annotation (Dialog(group="Inputs"));
  input SItf.ExtraPropertyExtrinsic[nV,nFP] mCs_FP={{0 for j in 1:nFP} for i in 1:nV}
    "# of atoms of each fission product in each volume"
    annotation (Dialog(group="Inputs"));
  // Reactivity Feedback
  parameter Integer nFeedback=0
    "# of linear reactivity feedbacks"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  input Real alphas_feedback[nFeedback]=fill(
      0,
      nFeedback) "Reactivity change per unit of vals_feedback"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  input Real vals_feedback[nFeedback]=vals_feedback_reference
    "Value that drives each feedback, e.g., fuel temperature"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  input Real vals_feedback_reference[nFeedback]=fill(
      1,
      nFeedback)
    "Value at which each feedback is zero"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  // Neutron Kinetics
  final parameter Integer nC=data.nC "# of delayed neutron precursor groups";
  input SItf.InverseTime dlambdas[nC]=fill(0, nC)
    "Change in decay constants for each precursor group"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
  input SItf.NonDim dalphas[nC]=fill(0, nC)
    "Change in normalized precursor fractions"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
  input SItf.NonDim dBeta=0
    "Change in effective delayed neutron fraction"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
  input SI.Time dLambda=0 "Change in prompt neutron generation time"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
  SItf.InverseTime lambdas[nC]=lambdas_start + dlambdas
    "Decay constants for each precursor group";
  SItf.NonDim alphas[nC]=alphas_start + dalphas
    "Normalized precursor fractions [betas = alphas*Beta]";
  SItf.NonDim Beta=Beta_start + dBeta
    "Effective delayed neutron fraction [Beta = sum(betas)]";
  SI.Time Lambda=Lambda_start + dLambda "Prompt neutron generation time";
  // Initialization
   final parameter SItf.InverseTime lambdas_start[nC]=data.lambdas
     "Decay constants for each precursor group"
     annotation (Dialog(tab="Initialization", group="Neutron Kinetics"));
   final parameter SItf.NonDim alphas_start[nC]=data.alphas
     "Normalized precursor fractions [betas = alphas*Beta]"
     annotation (Dialog(tab="Initialization", group="Neutron Kinetics"));
   final parameter SItf.NonDim Beta_start=data.Beta
     "Effective delayed neutron fraction [Beta = sum(betas)]"
     annotation (Dialog(tab="Initialization", group="Neutron Kinetics"));
  parameter SI.Time Lambda_start=1e-5 "Prompt neutron generation time"
    annotation (Dialog(tab="Kinetics", group="Neutron Kinetics"));
  final parameter SItf.NonDim betas_start[nC]=alphas_start*Beta_start
    "Delayed neutron fraction of each precursor group";
  parameter SI.Power Q_fission_start=Q_nominal
    "Initial fission power"
    annotation (Dialog(tab="Initialization"));
  // Advanced
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of nuclear kinetics balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  SItf.NonDim betas[nC]=alphas*Beta "Delayed neutron fraction of each precursor group";
  SItf.NonDim[nFeedback] rhos_feedback
    "Reactivity of each linear feedback";
  SItf.NonDim rho "Total reactivity";
  SItf.NonDim weights_importance[nV]
    "Worth of a neutron in each volume over the mean worth of a fission neutron";
  SI.Power Qs[nV] "Fission power and near-field decay heat in each volume";
  SI.Power Q_total=sum(Qs) "Fission power and near-field decay heat";
  SI.Power Q_fission(start=Q_fission_start)
    "Fission power, without decay heat";
  SI.Power Qs_decay[nV,nFP] "Near-field decay heat of each fission product per volume";
  SI.Power Qs_decay_V[nV]={sum(Qs_decay[i, :]) for i in 1:nV}
    "Near-field decay heat in each volume";
  SI.Power Q_decay=sum(Qs_decay_V) "Near-field decay heat of all volumes";
  SItf.NonDim eta=Q_decay/max(1, Q_fission)
    "Ratio of near-field decay heat to fission power";
  TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts_externalBalance_withTritium_withDecayHeat
    fissionProducts(
    nV=nV,
    Q_fission=Q_fission,
    Vs=Vs,
    fissionSources_start=fissionSources_start,
    nu_bar_start=nu_bar_start,
    w_f_start=w_f_start,
    SigmaF_start=SigmaF_start,
    dfissionSources=dfissionSources,
    dnu_bar=dnu_bar,
    dw_f=dw_f,
    dSigmaF=dSigmaF,
    dsigmasA=dsigmasA,
    dfissionYields=dfissionYields,
    dlambdas=dlambdas_FP,
    redeclare record Data = Data_FP,
    fissionTypes_start=fissionTypes_start,
    dfissionTypes=dfissionTypes,
    dw_near_decay=dw_near_decay,
    dw_far_decay=dw_far_decay,
    redeclare record Data_TR = Data_TR,
    dsigmasA_TR=dsigmasA_TR,
    dsigmasT_TR=dsigmasT_TR,
    dlambdas_TR=dlambdas_TR,
    mCs_TR=mCs_TR,
    mCs=mCs_FP,
    SF_Q_fission=SF_Q_fission) "Fission product model"
    annotation (Placement(transformation(extent={{-10,-10},{10,10}})));
  replaceable record Data_FP =
      TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.fissionProducts_0
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.FissionProducts.PartialFissionProduct
    "Fission product data" annotation (choicesAllMatching=true);
  final parameter Integer nFP=fissionProducts.data.nC "# of fission products"
    annotation (Dialog(tab="Kinetics"));
  final parameter Integer nFS=fissionProducts.data.nFS "# of fissile sources"
    annotation (Dialog(tab="Kinetics"));
  final parameter Integer nT=fissionProducts.data.nT
    "# of fission types (e.g., thermal/fast)"
    annotation (Dialog(tab="Kinetics"));
  parameter SItf.NonDim fissionSources_start[nFS]=fill(1/nFS, nFS)
    "Fraction of fissions in each fissile source, sum = 1" annotation (
      Dialog(tab="Kinetics", group=
          "Fission Sources"));
  parameter SItf.NonDim fissionTypes_start[nFS,nT]=fill(
      1/nT,
      nFS,
      nT)
    "Fraction of each fission type per source, sum(row) = 1"
    annotation (Dialog(tab="Kinetics", group=
          "Fission Sources"));
  parameter SItf.NonDim nu_bar_start=2.4 "Neutrons per fission" annotation (
      Dialog(tab="Kinetics", group=
          "Fission Sources"));
  parameter SI.Energy w_f_start=200e6*1.6022e-19 "Energy released per fission"
    annotation (Dialog(tab="Kinetics", group=
          "Fission Sources"));
  parameter SI.MacroscopicCrossSection SigmaF_start=1
    "Macroscopic fission cross-section of fissile material" annotation (Dialog(
        tab="Kinetics", group="Fission Sources"));
  input SItf.NonDim dfissionSources[nFS]=fill(0, nFS)
    "Change in fraction of fissions in each fissile source"
    annotation (Dialog(tab="Parameter Change", group=
          "Inputs: Fission Sources"));
  input SItf.NonDim dfissionTypes[nFS,nT]=fill(
      0,
      nFS,
      nT)
    "Change in fraction of each fission type per source"
    annotation (Dialog(tab="Parameter Change", group=
          "Inputs: Fission Sources"));
  input SItf.NonDim dnu_bar=0 "Change in neutrons per fission" annotation (
      Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SI.Energy dw_f=0 "Change in energy released per fission" annotation (
      Dialog(tab="Parameter Change", group="Inputs: Fission Sources"));
  input SI.MacroscopicCrossSection dSigmaF=0
    "Change in macroscopic fission cross-section of fissile material"
    annotation (Dialog(tab="Parameter Change", group=
          "Inputs: Fission Sources"));
  input SI.Area dsigmasA[nFP]=fill(0, nFP)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Products"));
  input Real dfissionYields[nFP,nFS,nT]=fill(
      0,
      nFP,
      nFS,
      nT)
    "Change in # of product atoms per fission, by source and type"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Fission Products"));
  input SItf.InverseTime dlambdas_FP[nFP]=fill(0, nFP)
    "Change in decay constants for each fission product" annotation (Dialog(tab=
         "Parameter Change", group="Inputs: Fission Products"));
  SItf.ExtraPropertyFlowRate[nV,nC] mC_gens "Net generation rate of each precursor group";
  input SI.Energy dw_near_decay[nFP]=fill(0, nFP)
    "Change in near-field energy released per decay (e.g., beta)"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Decay-Heat"));
  input SI.Energy dw_far_decay[nFP]=fill(0, nFP)
    "Change in far-field energy released per decay (e.g., gamma)"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Decay-Heat"));
  replaceable record Data_TR =
      TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.tritium_0 constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.Tritium.PartialTritium "Tritium contributor data"                                                                         annotation (
      choicesAllMatching=true);
  final parameter Integer nTR = fissionProducts.data_TR.nC "# of tritium contributors";
  input SI.Area dsigmasA_TR[nTR]=fill(0, fissionProducts.nTR)
    "Change in microscopic absorption cross-section"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Tritium Balance"));
  input SI.Area dsigmasT_TR[nTR]=fill(0, fissionProducts.nTR)
    "Change in microscopic cross-section for tritium generation"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Tritium Balance"));
  input SItf.InverseTime dlambdas_TR[nTR]=fill(0,
      fissionProducts.nTR) "Change in decay constants for each tritium contributor"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Tritium Balance"));
  input SItf.ExtraPropertyExtrinsic mCs_TR[nV,nTR]={{0 for j in 1
      :fissionProducts.nTR} for i in 1:fissionProducts.nV}
    "# of atoms of each tritium contributor in each volume" annotation(Dialog(group="Inputs"));
  input SItf.NonDim SF_Q_fission[nV]=fill(1/nV, nV)
    "Fraction of Q_fission in each volume, sum = 1"                                                     annotation(Dialog(group=
          "Shape Factors"));
  input SItf.NonDim SF_importance[nV]=fill(1, nV)
    "Worth of a neutron born in each volume, e.g., the adjoint flux; only the ratios count"
    annotation (Dialog(group="Shape Factors"));
  replaceable record Data_CP =
      TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts.corrosionProduct_0             constrainedby
    TRANSFORM.Nuclear.ReactorKinetics.Data.CorrosionProducts.PartialCorrosionProduct
    "Corrosion product data" annotation (choicesAllMatching=true);
  TRANSFORM.Nuclear.ReactorKinetics.Data.summary_traceSubstances summary_data(
    redeclare record Data_PG = Data,
    redeclare record Data_FP = Data_FP,
    redeclare record Data_TR = Data_TR,
    redeclare record Data_CP = Data_CP) "Names, indices and data of all trace substances"
    annotation (Placement(transformation(extent={{80,80},{100,100}})));
initial equation
  if not specifyPower then
    if energyDynamics == Dynamics.FixedInitial then
      Q_fission = Q_fission_start;
    elseif energyDynamics == Dynamics.SteadyStateInitial then
      der(Q_fission) = 0;
      assert(noEvent(Q_fission > (if N_external > 0 then 0 else 1e-6*Q_nominal)),
        "The reactor starts without power (Q_fission = " + String(Q_fission) + " W). SteadyStateInitial searches a steady power: without a neutron source (N_external) and without precursors at the start this is zero, and with a source it is positive only for a negative reactivity. To start at Q_fission_start set energyDynamics = FixedInitial.",
        AssertionLevel.warning);
    end if;
  end if;
equation
  rhos_feedback = {alphas_feedback[j]*(vals_feedback[j] -
    vals_feedback_reference[j]) for j in 1:nFeedback};
  rho = rho_input + sum(rhos_feedback[:]) + sum(weights_importance[i]*sum(
    fissionProducts.rhos[i, :]) for i in 1:nV) + sum(weights_importance[i]*sum(fissionProducts.rhos_TR[
    i, :]) for i in 1:nV);
  weights_importance = SF_importance*sum(SF_Q_fission)/sum(SF_Q_fission .* SF_importance);
  if specifyPower then
    Q_fission = Q_fission_input;
  else
    if energyDynamics == Dynamics.SteadyState then
         0 =(rho - Beta)/Lambda*Q_fission + sum({fissionProducts.w_f/(Lambda*
        fissionProducts.nu_bar)*weights_importance[i]*sum(lambdas .* mCs[i, :]) for i in 1:nV}) +
        fissionProducts.w_f/(Lambda*fissionProducts.nu_bar)*N_external;
    else
      der(Q_fission) = (rho - Beta)/Lambda*Q_fission + sum({fissionProducts.w_f/
        (Lambda*fissionProducts.nu_bar)*weights_importance[i]*sum(lambdas .* mCs[i, :]) for i in 1:nV})
         + fissionProducts.w_f/(Lambda*fissionProducts.nu_bar)*N_external;
    end if;
    assert(noEvent(Q_fission >= -1e-6*Q_nominal and (rho <= 0 or N_external > 0 or Q_fission >= 1e-9*Q_nominal)),
      "The fission power (Q_fission = " + String(Q_fission) + " W) is negative, or so small that it may not rise as it should with the reactivity rho = " + String(rho) + ". After a long time below critical without a neutron source it can be smaller than the error of the solver: give the source N_external that every reactor has. With energyDynamics = SteadyState, rho must stay below Beta.",
      AssertionLevel.warning);
  end if;
  mC_gens ={{betas[j]*fissionProducts.nu_bar/fissionProducts.w_f*Q_fission*
    SF_Q_fission[i] - lambdas[j]*mCs[i, j] for j in 1:nC} for i in 1:nV};
  for i in 1:nV loop
    Qs_decay[i, :] = fissionProducts.Qs_near_i[i,:];
    Qs[i] =Q_fission*SF_Q_fission[i] + sum(Qs_decay[i, :]);
  end for;
  annotation (
    defaultComponentName="kinetics",
    Icon(coordinateSystem(preserveAspectRatio=false), graphics={
        Rectangle(
          extent={{-100,-100},{100,100}},
          lineColor={0,0,127},
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid),
        Ellipse(
          extent={{28,-48.5},{40,-36.5}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Text(
          extent={{-149,138.5},{151,98.5}},
          textString="%name",
          textColor={0,0,255}),
        Ellipse(
          extent={{-14,7},{-2,19}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-6,11},{6,23}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{2,7},{14,19}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{2,-1},{14,11}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-6,3},{6,15}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-6,-5},{6,7}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-14,-1},{-2,11}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-41.5,-41},{-29.5,-29}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-33,-49},{-21,-37}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-41.5,-49},{-29.5,-37}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{25.5,-39.5},{37.5,-27.5}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{19.5,-45},{31.5,-33}},
          fillColor={255,0,0},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{-6.5,55},{5.5,67}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Polygon(
          points={{-5.5,40},{-0.5,30},{4.5,40},{-5.5,40}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Rectangle(
          extent={{-1,50},{0,40}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Polygon(
          points={{-5,5},{0,-5},{5,5},{-5,5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={-20,-23.5},
          rotation=-30),
        Rectangle(
          extent={{-0.5,5},{0.5,-5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={-15,-15},
          rotation=-30),
        Polygon(
          points={{-5,5},{0,-5},{5,5},{-5,5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={20,-23.5},
          rotation=30),
        Rectangle(
          extent={{-0.5,5},{0.5,-5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={15,-15},
          rotation=30),
        Ellipse(
          extent={{-13.5,-66.5},{-1.5,-54.5}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{1,-61.5},{13,-49.5}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Polygon(
          points={{-5,5},{0,-5},{5,5},{-5,5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={33.5,61},
          rotation=90),
        Rectangle(
          extent={{-0.5,5},{0.5,-5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={23.5,61},
          rotation=90),
        Rectangle(
          extent={{-0.5,5},{0.5,-5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={-34.5,61},
          rotation=90),
        Polygon(
          points={{-5,5},{0,-5},{5,5},{-5,5}},
          fillColor={0,0,0},
          fillPattern=FillPattern.Solid,
          pattern=LinePattern.None,
          lineColor={0,0,0},
          origin={-24.5,61},
          rotation=90),
        Ellipse(
          extent={{-64.5,55},{-52.5,67}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0}),
        Ellipse(
          extent={{53.5,55},{65.5,67}},
          fillColor={0,0,255},
          fillPattern=FillPattern.Sphere,
          pattern=LinePattern.None,
          lineColor={0,0,0})}),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Point kinetics for fuel that flows: the only state is the fission power, and the precursors, fission products and tritium contributors are inputs that the surrounding fluid volumes balance. For fuel that stays in place, and for how reactivity counts, see <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased\">PointKinetics_L1_powerBased</a>.</p>
<h4>Use</h4>
<ul>
<li>Give <code>mCs</code>, <code>mCs_FP</code>, <code>mCs_TR</code> and <code>Vs</code> for all parallel components together, that is, multiplied by the <code>nParallel</code> of the pipe.</li>
<li>Give shares <code>SF_Q_fission</code> that add up to 1; a warning says when they do not.</li>
<li>A neutron born at the edge of the core is worth less than one from its middle. Give the relative worth in <code>SF_importance</code>, for instance the adjoint flux in each volume; only the ratios count. The delayed neutrons of fuel at rest still make up for all of <code>Beta</code>. The input weights the delayed neutrons and the reactivity of fission products and tritium contributors in each volume. The shape of the feedbacks belongs in <code>alphas_feedback</code>, and <code>N_external</code> counts as average fission neutrons. By default all volumes count the same. Without a calculation of the adjoint flux, the fission rate per volume of fuel is a first estimate.</li>
<li>Add <code>mC_gens</code>, <code>fissionProducts.mC_gens</code> and <code>fissionProducts.mC_gens_TR</code> to the core volumes, and no other decay there: they already contain decay and absorption. Volumes outside the core need the decay from you.</li>
<li>Take <code>extraPropertiesNames</code> and <code>C_nominal</code> of the medium from <code>summary_data</code>, or, for OpenModelica, from constant instances of the same data records as in the example <code>PointKinetics_Drift_Test_flat</code>. In <code>summary_data</code>, <code>iPG</code>, <code>iFP</code>, <code>iTR</code> and <code>iCP</code> give the range of each kind. The model gives no source for the corrosion products.</li>
<li>Fission products and tritium contributors count with their full reactivity, not the change since the start, so a steady start needs a <code>rho_input</code> that offsets it. It also has to make up for the delayed neutrons of precursors that decay outside the core: the steady <code>rho</code> is above zero.</li>
<li><code>Qs</code> contains the fission power and the near-field decay power; add <code>fissionProducts.Qs_far</code> where the gamma rays are absorbed. With fission product decay energies in <code>Data_FP</code>, leave them out of <code>w_f_start</code>; otherwise they count twice.</li>
<li>When the reactor stays below critical for long, give <code>N_external</code>. Without a neutron source the power falls below the error of the solver, can become negative, and may not rise again.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/PointKinetics_L1_atomBased_external.html\">Point kinetics of a reactor</a> (web page).</p>
</html>"));
end PointKinetics_L1_atomBased_external;
