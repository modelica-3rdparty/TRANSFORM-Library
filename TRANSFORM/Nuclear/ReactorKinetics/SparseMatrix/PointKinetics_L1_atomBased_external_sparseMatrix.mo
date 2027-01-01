within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix;
model PointKinetics_L1_atomBased_external_sparseMatrix "Point kinetics model with an isotope list for flowing fuel"
  import TRANSFORM;
  import TRANSFORM.Types.Dynamics;
  import TRANSFORM.Math.fillArray_1D;

  constant String[:] extraPropertiesNames=cat(
      1,
      data.extraPropertiesNames,
      reactivity.data.extraPropertiesNames) "Names of groups";
  constant Real C_nominal[nC + reactivity.nC]=cat(
      1,
      data.C_nominal,
      reactivity.data.C_nominal)
    "Nominal amounts that scale the isotope balances";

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

  input SItf.ExtraPropertyExtrinsic[nV,nC + reactivity.nC] mCs_all
    "# of atoms in each volume, precursors first, then isotopes"
    annotation (Dialog(group="Inputs"));

  SItf.ExtraPropertyExtrinsic[nV,nC] mCs=mCs_all[:, 1:nC]
    "# of atoms of each precursor group in each volume";

  // Reactivity Feedback
  parameter Integer nFeedback=0 "# of linear reactivity feedbacks"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  input Real alphas_feedback[nFeedback]=fill(0, nFeedback)
    "Reactivity change per unit of vals_feedback"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  input Real vals_feedback[nFeedback]=vals_feedback_reference
    "Value that drives each feedback, e.g., fuel temperature"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  input Real vals_feedback_reference[nFeedback]=fill(1, nFeedback)
    "Value at which each feedback is zero"
    annotation (Dialog(tab="Kinetics", group="Inputs: Reactivity Feedback"));
  // Neutron Kinetics
  constant Integer nC=data.nC "# of delayed neutron precursor groups";
  input SItf.InverseTime dlambdas[nC]=fill(0, nC)
    "Change in decay constants for each precursor group" annotation (Dialog(tab="Parameter Change",
        group="Inputs: Neutron Kinetics"));
  input SItf.NonDim dalphas[nC]=fill(0, nC)
    "Change in normalized precursor fractions" annotation (
     Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
  input SItf.NonDim dBeta=0
    "Change in effective delayed neutron fraction"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
  input SI.Time dLambda=0 "Change in prompt neutron generation time" annotation (
     Dialog(tab="Parameter Change", group="Inputs: Neutron Kinetics"));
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
  parameter SI.Power Q_fission_start=Q_nominal "Initial fission power"
    annotation (Dialog(tab="Initialization"));
  // Advanced
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of nuclear kinetics balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  SItf.NonDim betas[nC]=alphas*Beta
    "Delayed neutron fraction of each precursor group";
  SItf.NonDim[nFeedback] rhos_feedback "Reactivity of each linear feedback";
  SItf.NonDim rho "Total reactivity";
  SItf.NonDim weights_importance[nV]
    "Worth of a neutron in each volume over the mean worth of a fission neutron";
  SI.Power Qs[nV] "Power in each volume, with near-field decay heat if includeDH";
  SI.Power Q_total=sum(Qs) "Fission power, with the near-field decay heat if includeDH";
  SI.Power Q_fission(start=Q_fission_start)
    "Fission power, without decay heat";

  parameter Boolean toggle_Reactivity=true
    "= true to include the reactivity of the isotopes"
    annotation (Evaluate=true, Dialog(group="Additional Reactivity"));
  parameter Boolean includeDH=false
    "= true to include the near-field decay heat in the power"
    annotation (Evaluate=true, Dialog(group="Additional Reactivity"));

  replaceable model Reactivity =
      TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Distributed.Isotopes_external_sparseMatrix
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Distributed.PartialIsotopesExternal
    "Isotope balances and reactivity" annotation (choicesAllMatching=true,
      Dialog(group="Additional Reactivity"));
  Reactivity reactivity(
    final nV=nV,
    final Q_fission=Q_fission,
    final Q_fission_start=Q_fission_start,
    final SF_Q_fission=SF_Q_fission,
    final mCs=mCs_all[:, nC + 1:end]) "Isotope model"
    annotation (Placement(transformation(extent={{-96,84},{-84,96}})));

  SItf.ExtraPropertyFlowRate[nV,nC] mC_gens
    "Net generation rate of each precursor group";
  SItf.ExtraPropertyFlowRate[nV,nC + reactivity.nC] mC_gens_all=cat(
      2,
      mC_gens,
      reactivity.mC_gens) "Net generation rate, precursors first, then isotopes";

  input SItf.NonDim SF_Q_fission[nV]=fill(1/nV, nV)
    "Fraction of Q_fission in each volume, sum = 1"
    annotation (Dialog(group="Shape Factors"));
  input SItf.NonDim SF_importance[nV]=fill(1, nV)
    "Worth of a neutron born in each volume, e.g., the adjoint flux; only the ratios count"
    annotation (Dialog(group="Shape Factors"));

  //   Real w_f_nu_bar=200e6*1.6e-19/2.4;
  SI.Energy ws_f_nu_bar[nV] "Energy of fissions and absorptions per fission neutron, in each volume"; // need to update nus[1] to nus[i]
  SI.Energy w_f_nu_bar "Energy of fissions and absorptions per fission neutron, all volumes together";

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
  // Energy over neutrons per volume, as phi of the isotope model counts them: n/Lambda = sum(Q_fission*SF_Q_fission./ws_f_nu_bar)
  for i in 1:nV loop
    ws_f_nu_bar[i] = (sum(reactivity.data.w_f[k]*reactivity.data.sigmasF[k]*reactivity.mCs[i, reactivity.data.actinideIndex[k]]
      for k in 1:reactivity.data.nA) + sum(reactivity.data.w_c[k]*reactivity.data.sigmasA[k]*reactivity.mCs[i, k] for k in 1:
      reactivity.data.nC))/TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Functions.fissileAmount(sum(reactivity.data.nus[1]*reactivity.data.sigmasF[k]*reactivity.mCs[i, reactivity.data.actinideIndex[
      k]] for k in 1:reactivity.data.nA));
  end for;
  w_f_nu_bar = 1/sum(SF_Q_fission[i]/ws_f_nu_bar[i] for i in 1:nV);
  weights_importance = SF_importance/(w_f_nu_bar*sum(SF_importance[i]*SF_Q_fission[i]/ws_f_nu_bar[i] for i in 1:nV));

  rhos_feedback = {alphas_feedback[j]*(vals_feedback[j] -
    vals_feedback_reference[j]) for j in 1:nFeedback};
  rho = rho_input + sum(rhos_feedback[:]) + (if toggle_Reactivity then sum(
    weights_importance[i]*sum(reactivity.rhos[i, :]) for i in 1:nV) else 0);
  if specifyPower then
    Q_fission = Q_fission_input;
  else
    if energyDynamics == Dynamics.SteadyState then
      0 = (rho - Beta)/Lambda*Q_fission + sum({w_f_nu_bar/Lambda*weights_importance[i]*sum(lambdas .*
        mCs[i, :]) for i in 1:nV}) + w_f_nu_bar/Lambda*N_external;
    else
      der(Q_fission) = (rho - Beta)/Lambda*Q_fission + sum({w_f_nu_bar/Lambda*weights_importance[i]*
        sum(lambdas .* mCs[i, :]) for i in 1:nV}) + w_f_nu_bar/Lambda*N_external;
    end if;
    assert(noEvent(Q_fission >= -1e-6*Q_nominal and (rho <= 0 or N_external > 0 or Q_fission >= 1e-9*Q_nominal)),
      "The fission power (Q_fission = " + String(Q_fission) + " W) is negative, or so small that it may not rise as it should with the reactivity rho = " + String(rho) + ". After a long time below critical without a neutron source it can be smaller than the error of the solver: give the source N_external that every reactor has. With energyDynamics = SteadyState, rho must stay below Beta.",
      AssertionLevel.warning);
  end if;
  mC_gens = {{betas[j]*1/ws_f_nu_bar[i]*Q_fission*SF_Q_fission[i] - lambdas[j]*mCs[i,
    j] for j in 1:nC} for i in 1:nV};
  for i in 1:nV loop
    Qs[i] = Q_fission*SF_Q_fission[i] + (if includeDH then reactivity.Qs_near[i]
       else 0);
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
<p>The kinetics of <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_atomBased_external\">PointKinetics_L1_atomBased_external</a>, but with one list of isotopes that contains the fissile ones, and without tritium contributors. For what the isotope data must contain and how they count, see <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.PointKinetics_L1_powerBased_sparseMatrix\">PointKinetics_L1_powerBased_sparseMatrix</a>.</p>
<h4>Equations</h4>
<pre>ws_f_nu_bar[i] = (sum(w_f*sigmasF*N_fuel) + sum(w_c*sigmasA*N))/(nu*sum(sigmasF*N_fuel))
w_f_nu_bar = 1/sum(SF_Q_fission[i]/ws_f_nu_bar[i])
der(Q_fission) = (rho - Beta)/Lambda*Q_fission + w_f_nu_bar/Lambda*(sum(weights_importance[i]*lambdas*mCs) + N_external)
weights_importance[i] = SF_importance[i]*sum(SF_Q_fission/ws_f_nu_bar)/sum(SF_importance*SF_Q_fission/ws_f_nu_bar)
mC_gens[i,j] = betas[j]*Q_fission*SF_Q_fission[i]/ws_f_nu_bar[i] - lambdas[j]*mCs[i,j]</pre>
<p>with the atoms <code>N</code> of each isotope in the volume <code>i</code> and <code>N_fuel</code> of the fissile ones. <code>ws_f_nu_bar[i]</code> is the energy that a volume releases per fission neutron. <code>Q_fission</code> contains the energy <code>w_c</code> of the absorbed neutrons, so with more of it the same power has fewer neutrons and precursors. <code>w_c</code> counts for every neutron that an isotope absorbs, also for one that causes a fission.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The energy per fission neutron changes slowly, with the amounts of the isotopes: its rate of change is left out of the power balance.</li>
</ul>
<h4>Use</h4>
<ul>
<li><code>mCs_all</code> and <code>mC_gens_all</code> hold the precursors first, then the isotopes in the order of the data; give the medium the same order.</li>
<li>The atoms of the fissile isotopes come from the fluid, so set them in its start values; <code>mCs_start</code> here is only a guess value. Without fissile atoms in every volume the run stops with a message.</li>
<li>A neutron born at the edge of the core is worth less than one from its middle. Give the relative worth in <code>SF_importance</code>, for instance the adjoint flux in each volume; only the ratios count. The delayed neutrons of fuel at rest still make up for all of <code>Beta</code>. The input weights the delayed neutrons and the reactivity of the isotopes in each volume. The shape of the feedbacks belongs in <code>alphas_feedback</code>, and <code>N_external</code> counts as average fission neutrons. By default all volumes count the same. Without a calculation of the adjoint flux, the fission rate per volume of fuel is a first estimate.</li>
<li>Decay heat needs both <code>includeDH</code> and the <code>Reactivity</code> model with decay heat.</li>
<li>When the reactor stays below critical for long, give <code>N_external</code>. Without a neutron source the power falls below the error of the solver, can become negative, and may not rise again.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/SparseMatrix/PointKinetics_L1_atomBased_external_sparseMatrix.html\">Point kinetics with a list of isotopes</a> (web page).</p>
</html>"));
end PointKinetics_L1_atomBased_external_sparseMatrix;
