within TRANSFORM.Nuclear.ReactorKinetics.SparseMatrix.Reactivity.Isotopes.Distributed;
model Isotopes_external_withDecayHeat_sparseMatrix "Isotopes | Sources, reactivity and decay heat"

  extends Distributed.Isotopes_external_sparseMatrix(Qs_near = {sum(Qs_near_i[i, :]) for i in 1:nV},Qs_far = {sum(Qs_far_i[i, :]) for i in 1:nV});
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
  SI.Power Qs_near_i[nV,nC]
    "Near-field decay power of each substance in each volume";
  SI.Power Qs_far_i[nV,nC]
    "Far-field decay power of each substance in each volume";
equation
  // Decay power from fission product decay
  Qs_near_i ={{w_near_decay[j]*data.lambdas[j]*mCs[i, j] for j in 1:nC} for i in 1:
    nV};
  Qs_far_i ={{w_far_decay[j]*data.lambdas[j]*mCs[i, j] for j in 1:nC} for i in 1:nV};

  annotation (defaultComponentName="reactivity",
  Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}})));
end Isotopes_external_withDecayHeat_sparseMatrix;
