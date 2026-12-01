within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model ParabolicFluxMass "Diffusion with the flow rate a parabola through three neighboring faces"
  extends PartialDistributedMassFlow;
  parameter Boolean fixedGeometry=true "= true if the geometry does not change in time: the matrix of each line is found once at the start; the run stops if it does"
    annotation (Dialog(tab="Advanced"));
protected
  Boolean noFaceState=(not (exposeState_a1 and faceAreas_1[1] > 0 or exposeState_b1 and faceAreas_1[nVs[1] + 1] > 0) or closedDim_1)
    "= true if no state is on a wall face with area, except along a closed line";
  Boolean enoughVolumes=(nVs[1] >= 3 or not (exposeState_a1 and faceAreas_1[1] > 0 or exposeState_b1 and faceAreas_1[nVs[1] + 1] > 0) or closedDim_1)
    "= true if a direction with an exposed state has at least three volumes";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_1[nC](
    each final n=nVs[1],
    each final nFM=nFM_1,
    each final fixedGeometry=fixedGeometry,
    each final exposeState_a=exposeState_a1,
    each final exposeState_b=exposeState_b1,
    final closedDim={closedDim_1 for ic in 1:nC},
    final faceAreas={faceAreas_1[:] for ic in 1:nC},
    final Vs={Vs[:] for ic in 1:nC},
    final dlengths={dlengths_1[:] for ic in 1:nC},
    final Ts={Cs_1[:, ic] for ic in 1:nC},
    final lambdas={D_abs_1[:, ic] for ic in 1:nC});
equation
  assert(noFaceState,
    "ParabolicFluxMass: a state on a wall face (exposeState) keeps that slice's concentration at the face; less accurate next to convection.",
    AssertionLevel.warning);
  assert(enoughVolumes,
    "ParabolicFluxMass: use at least three volumes in a direction with a state on a wall face; with one or two a wall with a source is less accurate than with ForwardDifference.",
    AssertionLevel.warning);
  for ic in 1:nC loop
    n_flows_1[:, ic] = line_1[ic].Q_flows;
  end for;
  annotation (Documentation(info="<html>
<p>The rule of <code>ParabolicFlux</code> for trace substances: the concentration of a volume is its average, except that of an end volume with an exposed state, and diffusion through a thick layer is exact in steady state. The limits are those of <code>ParabolicFlux</code>.</p>
</html>"));
end ParabolicFluxMass;
