within TRANSFORM.Nuclear.ReactorKinetics.Reactivity;
model FissionProducts_externalBalance_withTritium_withDecayHeat "Fission product and tritium sources and decay heat model"
  extends FissionProducts_externalBalance_withTritium;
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
  output SI.Power Qs_near[nV]
    "Near-field decay power in each volume"
    annotation (Dialog(
      tab="Outputs",
      group="Decay-Heat",
      enable=false));
  output SI.Power Qs_far[nV]
    "Far-field decay power in each volume"
    annotation (Dialog(
      tab="Outputs",
      group="Decay-Heat",
      enable=false));
  // Public, not protected: PointKinetics_L1_atomBased_external reads Qs_near_i, and
  // Modelica 3.6 section 4.1 forbids reading a protected element via dot notation.
  SI.Power Qs_near_i[nV,nC]
    "Near-field decay power of each substance in each volume";
  SI.Power Qs_far_i[nV,nC]
    "Far-field decay power of each substance in each volume";
equation
  // Decay power from fission product decay
  Qs_near_i ={{w_near_decay[j]*lambdas[j]*mCs[i, j] for j in 1:nC} for i in 1:
    nV};
  Qs_far_i ={{w_far_decay[j]*lambdas[j]*mCs[i, j] for j in 1:nC} for i in 1:nV};
  Qs_near = {sum(Qs_near_i[i, :]) for i in 1:nV};
  Qs_far = {sum(Qs_far_i[i, :]) for i in 1:nV};
  annotation (defaultComponentName="fissionProducts",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}})),
    Documentation(info="<html>
<p><a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.Reactivity.FissionProducts_externalBalance_withTritium\">FissionProducts_externalBalance_withTritium</a> with the decay heat of the fission products in each volume. The near-field part, such as that of beta rays, stays in the volume; the far-field part, such as that of gamma rays, may be absorbed elsewhere.</p>
<h4>Equations</h4>
<pre>Qs_near[i] = sum(w_near_decay*lambdas*mCs[i,:])
Qs_far[i] = sum(w_far_decay*lambdas*mCs[i,:])</pre>
<h4>Use</h4>
<ul>
<li>In <a href=\"modelica://TRANSFORM.Nuclear.ReactorKinetics.PointKinetics_L1_atomBased_external\">PointKinetics_L1_atomBased_external</a> the power <code>Qs</code> already contains <code>Qs_near</code>: add only <code>Qs_far</code>, where the gamma rays are absorbed. Used alone, the model only calculates the heat: add both.</li>
<li>Leave the decay energy of the products out of <code>w_f_start</code>, or it counts twice.</li>
<li>The decay of the tritium contributors gives no heat.</li>
</ul>
</html>"));
end FissionProducts_externalBalance_withTritium_withDecayHeat;
