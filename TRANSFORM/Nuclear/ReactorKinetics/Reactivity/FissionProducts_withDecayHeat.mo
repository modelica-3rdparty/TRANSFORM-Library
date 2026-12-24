within TRANSFORM.Nuclear.ReactorKinetics.Reactivity;
model FissionProducts_withDecayHeat "Fission product balance, reactivity and decay heat model"
  extends FissionProducts;
  parameter SI.Energy w_near_decay_start[nC]=data.w_near_decay
    "Near-field energy released per decay (e.g., beta)"
    annotation (Dialog(tab="Initialization", group="Decay-Heat"));
  parameter SI.Energy w_far_decay_start[nC]=data.w_far_decay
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
  output SI.Power Qs_near
    "Near-field decay power of all fission products"
    annotation (Dialog(
      tab="Outputs",
      group="Decay-Heat",
      enable=false));
  output SI.Power Qs_far
    "Far-field decay power of all fission products"
    annotation (Dialog(
      tab="Outputs",
      group="Decay-Heat",
      enable=false));
protected
  SI.Power Qs_near_i[nC]
    "Near-field decay power of each substance";
  SI.Power Qs_far_i[nC]
    "Far-field decay power of each substance";
equation
  // Decay power from fission product decay
  Qs_near_i ={w_near_decay[j]*lambdas[j]*mCs[j] for j in 1:nC};
  Qs_far_i ={w_far_decay[j]*lambdas[j]*mCs[j] for j in 1:nC};
  Qs_near = sum(Qs_near_i[:]);
  Qs_far = sum(Qs_far_i[:]);
  annotation (defaultComponentName="fissionProducts",
Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}})),
    Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts\">FissionProducts</a> with the decay heat of the products. The near-field part, such as that of beta rays, stays in the fuel; the far-field part, such as that of gamma rays, may be absorbed elsewhere.</p>
<h4>Equations</h4>
<pre>Qs_near = sum(w_near_decay*lambdas*mCs)
Qs_far = sum(w_far_decay*lambdas*mCs)</pre>
<h4>Use</h4>
<ul>
<li>The model only calculates the heat: add <code>Qs_near</code> and <code>Qs_far</code> to the energy balances where they are absorbed.</li>
<li>Leave the decay energy of the products out of <code>w_f_start</code>, or it counts twice.</li>
</ul>
</html>"));
end FissionProducts_withDecayHeat;
