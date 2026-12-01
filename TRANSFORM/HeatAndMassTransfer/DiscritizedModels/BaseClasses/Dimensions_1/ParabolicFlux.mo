within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1;
model ParabolicFlux "Heat flow a parabola through three neighboring faces"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_1.PartialDistributedFlow;
  parameter Boolean fixedGeometry=true "= true if the geometry does not change in time: the matrix of each line is found once at the start; the run stops if it does"
    annotation (Dialog(tab="Advanced"));
protected
  Boolean noFaceState=(not (exposeState_a1 and faceAreas_1[1] > 0 or exposeState_b1 and faceAreas_1[nVs[1] + 1] > 0) or closedDim_1)
    "= true if no state is on a wall face with area, except along a closed line";
  Boolean enoughVolumes=(nVs[1] >= 3 or not (exposeState_a1 and faceAreas_1[1] > 0 or exposeState_b1 and faceAreas_1[nVs[1] + 1] > 0) or closedDim_1)
    "= true if a direction with an exposed state has at least three volumes";
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_1(
    final n=nVs[1],
    final nFM=nFM_1,
    final fixedGeometry=fixedGeometry,
    final exposeState_a=exposeState_a1,
    final exposeState_b=exposeState_b1,
    final closedDim=closedDim_1,
    final faceAreas=faceAreas_1[:],
    final Vs=Vs[:],
    final dlengths=dlengths_1[:],
    final Ts=Ts_1[:],
    final lambdas=lambdas_1[:]);
equation
  assert(noFaceState,
    "ParabolicFlux: a state on a wall face (exposeState) keeps that slice's temperature at the face; less accurate next to convection.",
    AssertionLevel.warning);
  assert(enoughVolumes,
    "ParabolicFlux: use at least three volumes in a direction with a state on a wall face; with one or two a wall with a source is less accurate than with ForwardDifference.",
    AssertionLevel.warning);
  Q_flows_1[:] = line_1.Q_flows;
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
