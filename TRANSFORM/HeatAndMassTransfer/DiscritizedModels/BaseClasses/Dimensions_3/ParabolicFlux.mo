within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model ParabolicFlux "Heat flow a parabola through three neighboring faces"
  extends TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3.PartialDistributedFlow;
protected
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_1[nVs[2],nVs[3]](
    each final n=nVs[1],
    each final exposeState_a=exposeState_a1,
    each final exposeState_b=exposeState_b1,
    final closedDim={{closedDim_1[j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final faceAreas={{faceAreas_1[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final Vs={{Vs[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]},
    final dlengths={{dlengths_1[:, j, k] for k in 1:nVs[3]} for j in 1:nVs[2]});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_2[nVs[1],nVs[3]](
    each final n=nVs[2],
    each final exposeState_a=exposeState_a2,
    each final exposeState_b=exposeState_b2,
    final closedDim={{closedDim_2[i, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final faceAreas={{faceAreas_2[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final Vs={{Vs[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]},
    final dlengths={{dlengths_2[i, :, k] for k in 1:nVs[3]} for i in 1:nVs[1]});
  TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.ParabolicFluxLine line_3[nVs[1],nVs[2]](
    each final n=nVs[3],
    each final exposeState_a=exposeState_a3,
    each final exposeState_b=exposeState_b3,
    final closedDim={{closedDim_3[i, j] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final faceAreas={{faceAreas_3[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final Vs={{Vs[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]},
    final dlengths={{dlengths_3[i, j, :] for j in 1:nVs[2]} for i in 1:nVs[1]});
equation
  assert(not (Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_1[j, :].faceState) for j in 1:nVs[2]}) and not adiabaticDims[1]
    or Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_2[i, :].faceState) for i in 1:nVs[1]}) and not adiabaticDims[2]
    or Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_3[i, :].faceState) for i in 1:nVs[1]}) and not adiabaticDims[3]),
    "ParabolicFlux: a state on a wall face (exposeState) keeps that slice's temperature at the face, which is less accurate next to convection.",
    AssertionLevel.warning);
  assert(not (Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_1[j, :].faceState) for j in 1:nVs[2]}) and not adiabaticDims[1] and nVs[1] < 3
    or Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_2[i, :].faceState) for i in 1:nVs[1]}) and not adiabaticDims[2] and nVs[2] < 3
    or Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_3[i, :].faceState) for i in 1:nVs[1]}) and not adiabaticDims[3] and nVs[3] < 3),
    "ParabolicFlux: use at least three volumes in a direction with a state on a wall face.",
    AssertionLevel.warning);
  // One sum per flow: with the products as variables of their own, a tool may solve an equation for one of them and divide by an element of G0 that is zero
  for j in 1:nVs[2] loop
    for k in 1:nVs[3] loop
      for i in 1:nFM_1 loop
        Q_flows_1[i, j, k] = if adiabaticDims[1] then 0 else sum(line_1[j, k].G0[i, s]*line_1[j, k].scale[s]*0.5*(lambdas_1[s, j, k] + lambdas_1[s + 1, j, k])*(Ts_1[s, j, k] - Ts_1[s + 1, j, k]) for s in 1:nFM_1);
      end for;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for k in 1:nVs[3] loop
      for j in 1:nFM_2 loop
        Q_flows_2[i, j, k] = if adiabaticDims[2] then 0 else sum(line_2[i, k].G0[j, s]*line_2[i, k].scale[s]*0.5*(lambdas_2[i, s, k] + lambdas_2[i, s + 1, k])*(Ts_2[i, s, k] - Ts_2[i, s + 1, k]) for s in 1:nFM_2);
      end for;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for k in 1:nFM_3 loop
        Q_flows_3[i, j, k] = if adiabaticDims[3] then 0 else sum(line_3[i, j].G0[k, s]*line_3[i, j].scale[s]*0.5*(lambdas_3[i, j, s] + lambdas_3[i, j, s + 1])*(Ts_3[i, j, s] - Ts_3[i, j, s + 1]) for s in 1:nFM_3);
      end for;
    end for;
  end for;
  annotation (Documentation(info="<html>
<p>Heat flow between volumes for walls with few volumes. Use it as <code>ConductionModel</code> of <code>Conduction_3D</code> and the classes built on it. It is meant for walls with at least three volumes whose area changes along the heat flow, that have a heat source or that store heat. The default <code>ForwardDifference_1O</code> uses one flow and one area between the centers of two volumes instead.</p>
<h4>Method</h4>
<p>Each row of volumes along a dimension is a line of its own; there are no terms between dimensions. Inside a volume the heat flow is a parabola in the volume coordinate, the volume between the first face and a position. It goes through the flow rates at up to three neighboring faces. Constant source or storage in a wall of any shape makes the heat flow linear in this coordinate, so the parabola also covers a source and storage that vary along the wall.</p>
<pre>
-lambda*A*dT/dx = Q(v)                              along a line, v = volume coordinate
lambda[k]*(T[k] - T[k + 1]) = M[k, :]*Q             integrated over step k
Q = G*(lambda*temperature difference), G = inv(M)
</pre>
<p>A step is one flow rate, between two neighboring volumes or between a port and the end volume. Written out, with the conductivity of a step the mean of the values at its two ends:</p>
<pre>
Q[k] = sum(G0[k, j]*scale[j]*0.5*(lambda[j] + lambda[j + 1])*(T[j] - T[j + 1]) for j in 1:nFM)
</pre>
<p><code>ParabolicFluxLine</code> holds <code>G0</code> and <code>scale</code>, the geometry part. <code>Functions.parabolicFluxMatrix</code> finds <code>G0</code> once at the start, from the rows of <code>Functions.parabolicFluxWeights</code> and the integrals of <code>Functions.fluxMoments</code>. <code>scale</code> is 1 as long as the geometry does not change. The area inside a volume follows from its two face areas and its volume.</p>
<h4>Meaning of the temperatures</h4>
<ul>
<li>The temperature of a volume is its average, not the temperature at its center as in <code>ForwardDifference_1O</code>.</li>
<li>The state of an end volume that a port exposes is the temperature at the face. It stays there and holds all the heat of that volume. Next to convection, or with a large heat flow, the result is less accurate than with no exposed state. A warning says when a face with area has such a state. At the axis of a solid rod, a face without area, the state is the temperature of the axis instead of an average, and this does not apply. A small hole with a state on its face is the worst case when the heat source varies along the wall: expose no state there, or use more volumes.</li>
<li>At a port without an exposed state, the port temperature is the surface temperature.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>In steady state and with constant conductivity, the heat flow through a plane, cylinder or sphere layer without a source, and the temperatures of a uniformly heated solid rod or ball with no state at its surface, are exact.</li>
<li>Use at least three volumes in a direction. With one or two, a wall with a heat source and a state on a face is less accurate than with <code>ForwardDifference_1O</code>; a solid rod, or a wall with no state on a face, is not affected.</li>
<li>A step between two volumes uses flow rates at inner faces only, because the flow rate at a port may jump. Used further inside, the jump would first move a volume's temperature the wrong way. After a sudden change a volume away from it may still move slightly the other way; with volumes that grow along the line, more.</li>
<li>A heat source that jumps between neighboring volumes is less accurate than a smooth one, and can be less accurate than with <code>ForwardDifference_1O</code>.</li>
<li>An end face with an area of exactly zero, such as the axis of a solid rod, is treated as a face that no heat crosses. The matrix jumps between an inner radius of exactly zero and a very small one: use exactly 0 for a solid rod. A temperature held at a port whose face has zero area conducts heat through that face; connect it adiabatically.</li>
<li>A geometry that changes in time is handled by scaling the matrix with the resistance of each step (<code>ParabolicFluxLine</code>). This is exact if the wall keeps its shape (all sizes change by the same factor, or a plane wall whose volumes keep their proportions) and close if the radius ratio changes moderately. It is wrong, without a message, if the shape changes basically, such as a solid rod that gets a hole.</li>
<li>The flow of each step depends on all the steps of its line. The cost during the simulation grows with the square of the number of steps in a line, and the cost at the start with the cube. For a finely divided wall use <code>ForwardDifference_1O</code>, which is accurate there.</li>
<li>The flow model needs <code>faceAreas</code>, <code>dlengths</code> and <code>Vs</code>. <code>Conduction_3D</code> gives them; without them the run stops with a message.</li>
<li><code>adiabaticDims</code> sets the flow rates of a dimension to zero. Its matrices are still found, so its shape inputs are still needed.</li>
</ul>
</html>"));
end ParabolicFlux;
