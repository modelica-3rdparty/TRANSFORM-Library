within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model ParabolicFluxMass "Diffusion with the flow rate a parabola through three neighboring faces"
  extends PartialDistributedMassFlow;
  parameter Boolean fixedGeometry=true "= true if the geometry does not change in time: the matrix of each line is found once at the start; the run stops if it does"
    annotation (Dialog(tab="Advanced"));
protected
  Boolean noFaceState=(not (exposeState_a1 and max(faceAreas_1[1, :, :]) > 0 or exposeState_b1 and max(faceAreas_1[nVs[1] + 1, :, :]) > 0) or sum(if closedDim_1[i, j] then 0 else 1 for i in 1:size(closedDim_1, 1), j in 1:size(closedDim_1, 2)) == 0 or adiabaticDims[1]) and (not (exposeState_a2 and max(faceAreas_2[:, 1, :]) > 0 or exposeState_b2 and max(faceAreas_2[:, nVs[2] + 1, :]) > 0) or sum(if closedDim_2[i, j] then 0 else 1 for i in 1:size(closedDim_2, 1), j in 1:size(closedDim_2, 2)) == 0 or adiabaticDims[2]) and (not (exposeState_a3 and max(faceAreas_3[:, :, 1]) > 0 or exposeState_b3 and max(faceAreas_3[:, :, nVs[3] + 1]) > 0) or sum(if closedDim_3[i, j] then 0 else 1 for i in 1:size(closedDim_3, 1), j in 1:size(closedDim_3, 2)) == 0 or adiabaticDims[3])
    "= true if no state is on a wall face with area, except along a closed line";
  Boolean enoughVolumes=(nVs[1] >= 3 or not (exposeState_a1 and max(faceAreas_1[1, :, :]) > 0 or exposeState_b1 and max(faceAreas_1[nVs[1] + 1, :, :]) > 0) or sum(if closedDim_1[i, j] then 0 else 1 for i in 1:size(closedDim_1, 1), j in 1:size(closedDim_1, 2)) == 0 or adiabaticDims[1]) and (nVs[2] >= 3 or not (exposeState_a2 and max(faceAreas_2[:, 1, :]) > 0 or exposeState_b2 and max(faceAreas_2[:, nVs[2] + 1, :]) > 0) or sum(if closedDim_2[i, j] then 0 else 1 for i in 1:size(closedDim_2, 1), j in 1:size(closedDim_2, 2)) == 0 or adiabaticDims[2]) and (nVs[3] >= 3 or not (exposeState_a3 and max(faceAreas_3[:, :, 1]) > 0 or exposeState_b3 and max(faceAreas_3[:, :, nVs[3] + 1]) > 0) or sum(if closedDim_3[i, j] then 0 else 1 for i in 1:size(closedDim_3, 1), j in 1:size(closedDim_3, 2)) == 0 or adiabaticDims[3])
    "= true if a direction with an exposed state has at least three volumes";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_1[nVs[2],nVs[3],nC](
    each final n=nVs[1],
    each final nFM=nFM_1,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a1,
    each final exposeState_b=exposeState_b1,
    each final adiabatic=adiabaticDims[1],
    final closedDim={{{closedDim_1[j, k] for ic in 1:nC} for k in 1:nVs[3]} for j in 1:nVs[2]},
    final faceAreas={{{faceAreas_1[:, j, k] for ic in 1:nC} for k in 1:nVs[3]} for j in 1:nVs[2]},
    final Vs={{{Vs[:, j, k] for ic in 1:nC} for k in 1:nVs[3]} for j in 1:nVs[2]},
    final dlengths={{{dlengths_1[:, j, k] for ic in 1:nC} for k in 1:nVs[3]} for j in 1:nVs[2]},
    final Ts={{{Cs_1[:, j, k, ic] for ic in 1:nC} for k in 1:nVs[3]} for j in 1:nVs[2]},
    final lambdas={{{D_abs_1[:, j, k, ic] for ic in 1:nC} for k in 1:nVs[3]} for j in 1:nVs[2]});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_2[nVs[1],nVs[3],nC](
    each final n=nVs[2],
    each final nFM=nFM_2,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a2,
    each final exposeState_b=exposeState_b2,
    each final adiabatic=adiabaticDims[2],
    final closedDim={{{closedDim_2[i, k] for ic in 1:nC} for k in 1:nVs[3]} for i in 1:nVs[1]},
    final faceAreas={{{faceAreas_2[i, :, k] for ic in 1:nC} for k in 1:nVs[3]} for i in 1:nVs[1]},
    final Vs={{{Vs[i, :, k] for ic in 1:nC} for k in 1:nVs[3]} for i in 1:nVs[1]},
    final dlengths={{{dlengths_2[i, :, k] for ic in 1:nC} for k in 1:nVs[3]} for i in 1:nVs[1]},
    final Ts={{{Cs_2[i, :, k, ic] for ic in 1:nC} for k in 1:nVs[3]} for i in 1:nVs[1]},
    final lambdas={{{D_abs_2[i, :, k, ic] for ic in 1:nC} for k in 1:nVs[3]} for i in 1:nVs[1]});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_3[nVs[1],nVs[2],nC](
    each final n=nVs[3],
    each final nFM=nFM_3,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a3,
    each final exposeState_b=exposeState_b3,
    each final adiabatic=adiabaticDims[3],
    final closedDim={{{closedDim_3[i, j] for ic in 1:nC} for j in 1:nVs[2]} for i in 1:nVs[1]},
    final faceAreas={{{faceAreas_3[i, j, :] for ic in 1:nC} for j in 1:nVs[2]} for i in 1:nVs[1]},
    final Vs={{{Vs[i, j, :] for ic in 1:nC} for j in 1:nVs[2]} for i in 1:nVs[1]},
    final dlengths={{{dlengths_3[i, j, :] for ic in 1:nC} for j in 1:nVs[2]} for i in 1:nVs[1]},
    final Ts={{{Cs_3[i, j, :, ic] for ic in 1:nC} for j in 1:nVs[2]} for i in 1:nVs[1]},
    final lambdas={{{D_abs_3[i, j, :, ic] for ic in 1:nC} for j in 1:nVs[2]} for i in 1:nVs[1]});
equation
  assert(noFaceState,
    "ParabolicFluxMass: a state on a wall face (exposeState) keeps that slice's concentration at the face; less accurate next to convection.",
    AssertionLevel.warning);
  assert(enoughVolumes,
    "ParabolicFluxMass: use at least three volumes in a direction with a state on a wall face; with one or two a wall with a source is less accurate than with ForwardDifference.",
    AssertionLevel.warning);
  for j in 1:nVs[2] loop
    for k in 1:nVs[3] loop
      for ic in 1:nC loop
        n_flows_1[:, j, k, ic] = line_1[j, k, ic].Q_flows;
      end for;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for k in 1:nVs[3] loop
      for ic in 1:nC loop
        n_flows_2[i, :, k, ic] = line_2[i, k, ic].Q_flows;
      end for;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for ic in 1:nC loop
        n_flows_3[i, j, :, ic] = line_3[i, j, ic].Q_flows;
      end for;
    end for;
  end for;
  annotation (Documentation(info="<html>
<p>The rule of <code>ParabolicFlux</code> for trace substances: the concentration of a volume is its average, except that of an end volume with an exposed state, and diffusion through a thick layer is exact in steady state. The limits are those of <code>ParabolicFlux</code>.</p>
</html>"));
end ParabolicFluxMass;
