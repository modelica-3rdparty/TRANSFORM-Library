within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix;
model PointKinetics_L1_powerBased_sparseMatrix "Point kinetics model with an isotope list for the fuel"
  import TRANSFORM;
  import TRANSFORM.Types.Dynamics;
  import TRANSFORM.Math.fillArray_1D;
  parameter SI.Power Q_nominal=1e6
    "Total nominal reactor power (fission + decay)";
  parameter Boolean specifyPower=false
    "= true to specify the fission power, false to solve for it";
  replaceable record Data =
      TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.precursorGroups_6_TRACEdefault
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups.PartialPrecursorGroup
    "Precursor group data" annotation (choicesAllMatching=true);
  Data data "Precursor group data";
  replaceable record Data_DH =
      TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat.decayHeat_0
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.Data.DecayHeat.PartialDecayHeat_powerBased
    "Decay heat data" annotation (choicesAllMatching=true);
  Data_DH data_DH "Decay heat data";
  // Inputs
  input SI.Power Q_fission_input=Q_nominal
    "Fission power if specifyPower"
    annotation (Dialog(group="Inputs", enable=specifyPower));
  input SI.Power Q_external=0 "Power from external source of neutrons"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim rho_input=0 "Reactivity from outside, e.g., control rods"
    annotation (Dialog(group="Inputs"));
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
  final parameter Integer nC=data.nC "# of delayed neutron precursor groups";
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
  // Decay-heat
  final parameter Integer nDH=data_DH.nC "# of decay heat groups"
    annotation (Dialog(tab="Kinetics", group="Decay-Heat"));
  input SItf.InverseTime dlambdas_dh[nDH]=fill(0, nDH)
    "Change in decay constant of each decay heat group"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Decay-Heat"));
  input SItf.NonDim defs_dh[nDH]=fill(0, nDH)
    "Change in fraction of fission power into each decay heat group"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Decay-Heat"));
  SItf.InverseTime lambdas_dh[nDH]=lambdas_dh_start + dlambdas_dh
    "Decay constant of each decay heat group";
  SItf.NonDim efs_dh[nDH]=efs_dh_start + defs_dh "Fraction of fission power into each decay heat group";
  // Initialization
  final parameter SItf.InverseTime lambdas_start[nC]=data.lambdas
    "Decay constants for each precursor group"
    annotation (Dialog(tab="Kinetics", group="Neutron Kinetics"));
  final parameter SItf.NonDim alphas_start[nC]=data.alphas
    "Normalized precursor fractions [betas = alphas*Beta]"
    annotation (Dialog(tab="Kinetics", group="Neutron Kinetics"));
  final parameter SItf.NonDim Beta_start=data.Beta
    "Effective delayed neutron fraction [Beta = sum(betas)]"
    annotation (Dialog(tab="Kinetics", group="Neutron Kinetics"));
  parameter SI.Time Lambda_start=1e-5 "Prompt neutron generation time"
    annotation (Dialog(tab="Kinetics", group="Neutron Kinetics"));
  final parameter SItf.NonDim betas_start[nC]=alphas_start*Beta_start
    "Delayed neutron fraction of each precursor group";
  final parameter SItf.InverseTime lambdas_dh_start[nDH]=data_DH.lambdas
    "Decay constant of each decay heat group" annotation (Dialog(tab="Kinetics", group="Decay-Heat"));
  final parameter SItf.NonDim efs_dh_start[nDH]=data_DH.efs
    "Fraction of fission power into each decay heat group"
    annotation (Dialog(tab="Kinetics", group="Decay-Heat"));
  parameter SI.Power Q_fission_start=Q_nominal/(1 + sum(efs_dh_start))
    "Initial fission power" annotation (Dialog(tab="Initialization"));
  parameter SI.Power[nC] Cs_start={betas_start[j]/(lambdas_start[j]*Lambda_start)
      *Q_fission_start for j in 1:nC}
    "Initial precursor amounts expressed as power"
    annotation (Dialog(tab="Initialization", enable=not use_history));
  parameter SI.Energy Es_start[nDH]={Q_fission_start*efs_dh_start[j]/
      lambdas_dh_start[j] for j in 1:nDH} "Initial decay heat energy of each group"
    annotation (Dialog(tab="Initialization", enable=not use_history));
  parameter Boolean use_history=false "= true to start precursors and decay heat from a power history"
    annotation (Dialog(tab="Kinetics", group="Decay-Heat"));
  parameter Real[:,2] history=fill(
      0,
      0,
      2) "Power history up to the start of the run, rows of {time in s, power in W}" annotation (Dialog(
      tab="Kinetics",
      group="Decay-Heat",
      enable=use_history));
  parameter Boolean includeDH=false "= true if the power history includes decay heat"
    annotation (Dialog(
      tab="Kinetics",
      group="Decay-Heat",
      enable=use_history));
  final parameter SI.Power Cs_start_history[nC](each fixed=false) "Initial precursor amounts from the power history";
  final parameter SI.Energy Es_start_history[nDH](each fixed=false) "Initial decay heat energy from the power history";
  // Advanced
  parameter Dynamics energyDynamics=Dynamics.DynamicFreeInitial
    "Formulation of nuclear kinetics balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics traceDynamics=energyDynamics
    "Formulation of neutron precursor balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  parameter Dynamics decayheatDynamics=energyDynamics
    "Formulation of decay heat balances"
    annotation (Dialog(tab="Advanced", group="Dynamics"));
  SItf.NonDim betas[nC]=alphas*Beta "Delayed neutron fraction of each precursor group";
  SItf.NonDim[nFeedback] rhos_feedback "Reactivity of each linear feedback";
  SItf.NonDim rho "Total reactivity";
  SI.Power Q_total "Fission power and decay heat";
  SI.Power Q_fission(start=Q_fission_start)
    "Fission power, without decay heat";
  SI.Power Qs_decay[nDH] "Decay heat of each group";
  SI.Power Q_decay=sum(Qs_decay[:]) "Total decay heat";
  SItf.NonDim eta=Q_decay/max(1, Q_fission)
    "Ratio of decay heat to fission power";
  SI.Power Cs[nC](start=if use_history then {Cs_start_history[j] for j in 1:nC}
         else Cs_start) "Precursor amounts expressed as power";
  SI.Energy Es[nDH](start=if use_history then {Es_start_history[j] for j in 1:
        nDH} else Es_start) "Decay heat energy still to be released by each group";

  parameter Boolean toggle_Reactivity=true
    "= true to include the reactivity of the isotopes"
    annotation (Evaluate=true,Dialog(group="Additional Reactivity"));

  replaceable model Reactivity =
      TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped.Isotopes_sparseMatrix
    constrainedby TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped.PartialIsotopes
    "Isotope balances and reactivity" annotation (choicesAllMatching=true,
      Dialog(group="Additional Reactivity"));
  Reactivity reactivity(final Q_fission=Q_fission, final Q_fission_start=
        Q_fission_start) "Isotope model"
    annotation (Placement(transformation(extent={{-96,84},{-84,96}})));

initial equation
  // Without use_history the table is not used, so nothing in it may stop the run
  (Cs_start_history,Es_start_history) =
    TRANSFORM.Nuclear.ReactorKinetics.Functions.Initial_powerBased_powerHistory(
    if use_history then history else zeros(size(history, 1), 2),
    lambdas_start,
    alphas_start,
    Beta_start,
    Lambda_start,
    lambdas_dh_start,
    efs_dh_start,
    includeDH=includeDH);
  if not specifyPower then
    if energyDynamics == Dynamics.FixedInitial then
      Q_fission = Q_fission_start;
    elseif energyDynamics == Dynamics.SteadyStateInitial then
      der(Q_fission) = 0;
      assert(noEvent(Q_fission > (if Q_external > 0 then 0 else 1e-6*Q_nominal)),
        "The reactor starts without power (Q_fission = " + String(Q_fission) + " W). SteadyStateInitial searches a steady power: without a neutron source (Q_external) this is zero unless the total reactivity is exactly zero, and with a source it is positive only for a negative reactivity. To start at Q_fission_start set energyDynamics = FixedInitial.",
        AssertionLevel.warning);
    end if;
  end if;
  if traceDynamics == Dynamics.FixedInitial then
    if use_history then
      Cs = {Cs_start_history[j] for j in 1:nC};
    else
      Cs = Cs_start;
    end if;
  elseif traceDynamics == Dynamics.SteadyStateInitial then
    der(Cs) = fill(0, nC);
  end if;
  if decayheatDynamics == Dynamics.FixedInitial then
    if use_history then
      Es = {Es_start_history[j] for j in 1:nDH};
    else
      Es = Es_start;
    end if;
  elseif decayheatDynamics == Dynamics.SteadyStateInitial then
    der(Es) = fill(0, nDH);
  end if;
equation

  rhos_feedback = {alphas_feedback[j]*(vals_feedback[j] -
    vals_feedback_reference[j]) for j in 1:nFeedback};
  rho = rho_input + sum(rhos_feedback[:]) + (if toggle_Reactivity then +sum(
    reactivity.rhos[:]) else 0) + sum(reactivity.rhos_ext[:]);
  // this old line is retained to show the autocorrection for negative reactivity that may be a good idea to add
  //if toggle_Reactivity then -sum(reactivity.rhos_start[:]) + sum(reactivity.rhos[:]) else 0)

  if specifyPower then
    Q_fission = Q_fission_input;
  else
    if energyDynamics == Dynamics.SteadyState then
      0 = (rho - Beta)/Lambda*Q_fission + sum(lambdas .* Cs[:]) + Q_external/
        Lambda;
    else
      der(Q_fission) = (rho - Beta)/Lambda*Q_fission + sum(lambdas .* Cs[:]) +
        Q_external/Lambda;
    end if;
    assert(noEvent(Q_fission >= -1e-6*Q_nominal and (rho <= 0 or Q_external > 0 or Q_fission >= 1e-9*Q_nominal)),
      "The fission power (Q_fission = " + String(Q_fission) + " W) is negative, or so small that it may not rise as it should with the reactivity rho = " + String(rho) + ". After a long time below critical without a neutron source it can be smaller than the error of the solver: give the source Q_external that every reactor has. With energyDynamics = SteadyState, rho must stay below Beta.",
      AssertionLevel.warning);
  end if;
  if traceDynamics == Dynamics.SteadyState then
    zeros(nC) = betas ./ Lambda*Q_fission - lambdas .* Cs[:];
  else
    der(Cs[:]) = betas ./ Lambda*Q_fission - lambdas .* Cs[:];
  end if;
  Qs_decay[:] = lambdas_dh .* Es[:];
  Q_total = Q_fission + sum(Qs_decay[:]);
  if decayheatDynamics == Dynamics.SteadyState then
    for j in 1:nDH loop
      0 = efs_dh[j]*Q_fission - lambdas_dh[j]*Es[j];
    end for;
  else
    for j in 1:nDH loop
      der(Es[j]) = efs_dh[j]*Q_fission - lambdas_dh[j]*Es[j];
    end for;
  end if;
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
<p>The kinetics of <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_powerBased\">PointKinetics_L1_powerBased</a>, but the neutron flux follows from the atoms and cross-sections of the fissile isotopes in the data of <code>Reactivity</code>, not from a macroscopic cross-section.</p>
<h4>Use</h4>
<ul>
<li>Redeclare the data of the <code>Reactivity</code> model and give its <code>mCs_start</code>, the atoms of the fissile isotopes included: without them the flux is undefined, and the run stops with a message.</li>
<li>The isotopes count with their full reactivity, not the change since the start, so a steady start needs a <code>rho_input</code> that offsets it. The isotopes listed in <code>actinideIndex</code> of the data add no reactivity, all others count as absorbers: give the effect of burnup through <code>rho_input</code>.</li>
<li><code>Q_total</code> is the fission power and the decay heat of <code>Data_DH</code>. The decay heat that a <code>Reactivity</code> model with decay heat calculates, <code>reactivity.Q_near</code> and <code>reactivity.Q_far</code>, is not in it: add it yourself, and leave <code>Data_DH</code> at its default, or it counts twice.</li>
<li>When the reactor stays below critical for long, give <code>Q_external</code>. Without a neutron source the power falls below the error of the solver, can become negative, and may not rise again.</li>
</ul>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Nuclear/ReactorKinetics/SparseMatrix/PointKinetics_L1_powerBased_sparseMatrix.html\">Point kinetics with a list of isotopes</a> (web page).</p>
</html>"));
end PointKinetics_L1_powerBased_sparseMatrix;
