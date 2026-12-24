within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped;
model Isotopes_withDecayHeat_sparseMatrix "Isotopes | Balance, reactivity and decay heat"
  extends Isotopes_sparseMatrix(Q_near=sum(Qs_near_i[:]),Q_far = sum(Qs_far_i[:]));
  final parameter SI.Energy w_near_decay_start[nC]=data.w_near_decay
    "Near-field energy released per decay (e.g., beta)"
    annotation (Dialog(tab="Initialization", group="Decay-Heat"));
  final parameter SI.Energy w_far_decay_start[nC]=data.w_far_decay
    "Far-field energy released per decay (e.g., gamma)"
    annotation (Dialog(tab="Initialization", group="Decay-Heat"));
  input SI.Energy dw_near_decay[nC]=fill(0, nC)
    "Change in near-field energy released per decay (e.g., beta)"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Decay-Heat"));
  input SI.Energy dw_far_decay[nC]=fill(0, nC)
    "Change in far-field energy released per decay (e.g., gamma)"
    annotation (Dialog(tab="Parameter Change", group="Inputs: Decay-Heat"));
  SI.Energy w_near_decay[nC]=w_near_decay_start+dw_near_decay
    "Near-field energy released per decay (e.g., beta)";
  SI.Energy w_far_decay[nC]=w_far_decay_start+dw_far_decay
    "Far-field energy released per decay (e.g., gamma)";

protected
  SI.Power Qs_near_i[nC]
    "Near-field decay power of each substance";
  SI.Power Qs_far_i[nC]
    "Far-field decay power of each substance";
equation
  // Decay power from isotope decay
  Qs_near_i ={w_near_decay[j]*data.lambdas[j]*mCs[j] for j in 1:nC};
  Qs_far_i ={w_far_decay[j]*data.lambdas[j]*mCs[j] for j in 1:nC};

  annotation (defaultComponentName="reactivity",
Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}})),
    Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Lumped.Isotopes_sparseMatrix\">Isotopes_sparseMatrix</a> with the decay heat of the isotopes. The near-field part, such as that of beta rays, stays in the fuel; the far-field part, such as that of gamma rays, may be absorbed elsewhere.</p>
<h4>Equations</h4>
<pre>Q_near = sum(w_near_decay*lambdas*mCs)
Q_far = sum(w_far_decay*lambdas*mCs)</pre>
<h4>Use</h4>
<ul>
<li>The kinetics model does not add this heat to its power: add <code>Q_near</code> and <code>Q_far</code> to the energy balances where they are absorbed.</li>
<li>Leave the decay energy of the isotopes out of <code>w_f</code> of the data, or it counts twice.</li>
</ul>
</html>"));
end Isotopes_withDecayHeat_sparseMatrix;
