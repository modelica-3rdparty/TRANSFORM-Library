within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model ParabolicFlux "Heat flow a parabola through three neighboring faces"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3.PartialDistributedFlow;
  parameter Boolean fixedGeometry=true "= true if the geometry does not change in time: the matrix of each line is found once at the start; the run stops if it does"
    annotation (Dialog(tab="Advanced"));
protected
  Boolean noFaceState=(not (exposeState_a1 and max(faceAreas_1[1, :, :]) > 0 or exposeState_b1 and max(faceAreas_1[nVs[1] + 1, :, :]) > 0) or sum(if closedDim_1[i, j] then 0 else 1 for i in 1:size(closedDim_1, 1), j in 1:size(closedDim_1, 2)) == 0 or adiabaticDims[1]) and (not (exposeState_a2 and max(faceAreas_2[:, 1, :]) > 0 or exposeState_b2 and max(faceAreas_2[:, nVs[2] + 1, :]) > 0) or sum(if closedDim_2[i, j] then 0 else 1 for i in 1:size(closedDim_2, 1), j in 1:size(closedDim_2, 2)) == 0 or adiabaticDims[2]) and (not (exposeState_a3 and max(faceAreas_3[:, :, 1]) > 0 or exposeState_b3 and max(faceAreas_3[:, :, nVs[3] + 1]) > 0) or sum(if closedDim_3[i, j] then 0 else 1 for i in 1:size(closedDim_3, 1), j in 1:size(closedDim_3, 2)) == 0 or adiabaticDims[3])
    "= true if no state is on a wall face with area, except along a closed line";
  Boolean enoughVolumes=(nVs[1] >= 3 or not (exposeState_a1 and max(faceAreas_1[1, :, :]) > 0 or exposeState_b1 and max(faceAreas_1[nVs[1] + 1, :, :]) > 0) or sum(if closedDim_1[i, j] then 0 else 1 for i in 1:size(closedDim_1, 1), j in 1:size(closedDim_1, 2)) == 0 or adiabaticDims[1]) and (nVs[2] >= 3 or not (exposeState_a2 and max(faceAreas_2[:, 1, :]) > 0 or exposeState_b2 and max(faceAreas_2[:, nVs[2] + 1, :]) > 0) or sum(if closedDim_2[i, j] then 0 else 1 for i in 1:size(closedDim_2, 1), j in 1:size(closedDim_2, 2)) == 0 or adiabaticDims[2]) and (nVs[3] >= 3 or not (exposeState_a3 and max(faceAreas_3[:, :, 1]) > 0 or exposeState_b3 and max(faceAreas_3[:, :, nVs[3] + 1]) > 0) or sum(if closedDim_3[i, j] then 0 else 1 for i in 1:size(closedDim_3, 1), j in 1:size(closedDim_3, 2)) == 0 or adiabaticDims[3])
    "= true if a direction with an exposed state has at least three volumes";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_1[nVs[2],nVs[3]](
    each final n=nVs[1],
    each final nFM=nFM_1,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a1,
    each final exposeState_b=exposeState_b1,
    each final adiabatic=adiabaticDims[1],
    final closedDim={{closedDim_1[j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final faceAreas={{faceAreas_1[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final Vs={{Vs[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final dlengths={{dlengths_1[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final Ts={{Ts_1[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final lambdas={{lambdas_1[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_2[nVs[1],nVs[3]](
    each final n=nVs[2],
    each final nFM=nFM_2,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a2,
    each final exposeState_b=exposeState_b2,
    each final adiabatic=adiabaticDims[2],
    final closedDim={{closedDim_2[i, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final faceAreas={{faceAreas_2[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final Vs={{Vs[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final dlengths={{dlengths_2[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final Ts={{Ts_2[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final lambdas={{lambdas_2[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_3[nVs[1],nVs[2]](
    each final n=nVs[3],
    each final nFM=nFM_3,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a3,
    each final exposeState_b=exposeState_b3,
    each final adiabatic=adiabaticDims[3],
    final closedDim={{closedDim_3[i, j] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final faceAreas={{faceAreas_3[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final Vs={{Vs[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final dlengths={{dlengths_3[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final Ts={{Ts_3[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final lambdas={{lambdas_3[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]});
equation
  assert(noFaceState,
    "ParabolicFlux: a state on a wall face (exposeState) keeps that slice's temperature at the face; less accurate next to convection.",
    AssertionLevel.warning);
  assert(enoughVolumes,
    "ParabolicFlux: use at least three volumes in a direction with a state on a wall face; with one or two a wall with a source is less accurate than with ForwardDifference.",
    AssertionLevel.warning);
  for j in 1:nVs[2] loop
    for k in 1:nVs[3] loop
      Q_flows_1[:, j, k] = line_1[j, k].Q_flows;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for k in 1:nVs[3] loop
      Q_flows_2[i, :, k] = line_2[i, k].Q_flows;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      Q_flows_3[i, j, :] = line_3[i, j].Q_flows;
    end for;
  end for;
  annotation (Documentation(info="<html>
<p>Heat flow in a wall whose area changes along the heat flow, that has a heat source or that stores heat, with few volumes. Inside a volume the heat flow follows a parabola in the volume, through the flows at the faces of the line; a step between two volumes uses flows at inner faces only. The area follows from the two faces and the volume.</p>
<h4>Use</h4>
<ul>
<li>Use at least three volumes in a direction. With one or two, a wall with a heat source and a state on a face is less accurate than with <code>ForwardDifference_1O</code>; a solid rod, or a wall with no state on a face, is not affected.</li>
<li>The temperature of a volume is its average, not the temperature at its center as in <code>ForwardDifference_1O</code>. At a port without an exposed state, the port temperature is the surface temperature.</li>
<li>The state of an end volume that a port exposes stays at the face and holds all its heat there. Next to convection, or with a large heat flow, such a face makes the result less accurate than no exposed state. At a rod's axis it makes no difference.</li>
<li>A temperature held at a port whose face has zero area, such as a rod's axis, conducts heat through that face; connect it adiabatically.</li>
<li>A heat source that jumps between neighboring volumes is less accurate than a smooth one, and can be less accurate than with <code>ForwardDifference_1O</code>.</li>
<li>After a sudden change a volume away from it may move slightly the other way; with volumes that grow along the line, more.</li>
<li>With <code>fixedGeometry = true</code> the matrix of each line is found once at the start, and a geometry that changes stops the run; set it to false for a geometry that changes, at more solver time.</li>
</ul>
</html>"));
end ParabolicFlux;
