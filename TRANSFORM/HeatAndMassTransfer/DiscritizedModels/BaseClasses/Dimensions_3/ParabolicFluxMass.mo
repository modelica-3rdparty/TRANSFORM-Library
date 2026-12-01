within TRANSFORM.HeatAndMassTransfer.DiscritizedModels.BaseClasses.Dimensions_3;
model ParabolicFluxMass "Diffusion with the flow rate a parabola through three neighboring faces"
  extends PartialDistributedMassFlow;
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
    "ParabolicFluxMass: a state on a wall face (exposeState) keeps that slice's concentration at the face, which is less accurate next to convection.",
    AssertionLevel.warning);
  assert(not (Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_1[j, :].faceState) for j in 1:nVs[2]}) and not adiabaticDims[1] and nVs[1] < 3
    or Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_2[i, :].faceState) for i in 1:nVs[1]}) and not adiabaticDims[2] and nVs[2] < 3
    or Modelica.Math.BooleanVectors.anyTrue({Modelica.Math.BooleanVectors.anyTrue(line_3[i, :].faceState) for i in 1:nVs[1]}) and not adiabaticDims[3] and nVs[3] < 3),
    "ParabolicFluxMass: use at least three volumes in a direction with a state on a wall face.",
    AssertionLevel.warning);
  // One sum per flow: with the products as variables of their own, a tool may solve an equation for one of them and divide by an element of G0 that is zero
  for j in 1:nVs[2] loop
    for k in 1:nVs[3] loop
      for ic in 1:nC loop
        for i in 1:nFM_1 loop
          n_flows_1[i, j, k, ic] = if adiabaticDims[1] then 0 else sum(line_1[j, k].G0[i, s]*line_1[j, k].scale[s]*0.5*(D_abs_1[s, j, k, ic] + D_abs_1[s + 1, j, k, ic])*(Cs_1[s, j, k, ic] - Cs_1[s + 1, j, k, ic]) for s in 1:nFM_1);
        end for;
      end for;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for k in 1:nVs[3] loop
      for ic in 1:nC loop
        for j in 1:nFM_2 loop
          n_flows_2[i, j, k, ic] = if adiabaticDims[2] then 0 else sum(line_2[i, k].G0[j, s]*line_2[i, k].scale[s]*0.5*(D_abs_2[i, s, k, ic] + D_abs_2[i, s + 1, k, ic])*(Cs_2[i, s, k, ic] - Cs_2[i, s + 1, k, ic]) for s in 1:nFM_2);
        end for;
      end for;
    end for;
  end for;
  for i in 1:nVs[1] loop
    for j in 1:nVs[2] loop
      for ic in 1:nC loop
        for k in 1:nFM_3 loop
          n_flows_3[i, j, k, ic] = if adiabaticDims[3] then 0 else sum(line_3[i, j].G0[k, s]*line_3[i, j].scale[s]*0.5*(D_abs_3[i, j, s, ic] + D_abs_3[i, j, s + 1, ic])*(Cs_3[i, j, s, ic] - Cs_3[i, j, s + 1, ic]) for s in 1:nFM_3);
        end for;
      end for;
    end for;
  end for;
  annotation (Documentation(info="<html>
<p>The rule of <code>ParabolicFlux</code> for trace substances. Use it as <code>DiffusionModel</code> of <code>HMTransfer_3D</code> and the classes built on it. The default is <code>ForwardDifferenceMass_1O</code>.</p>
<h4>Method</h4>
<p>As in <code>ParabolicFlux</code>, with the concentration in place of the temperature and the diffusion coefficient in place of the conductivity. For step <code>k</code> of a line and each substance <code>ic</code>:</p>
<pre>
n_flow[k, ic] = sum(G0[k, j]*scale[j]*0.5*(D_ab[j, ic] + D_ab[j + 1, ic])*(C[j, ic] - C[j + 1, ic]) for j in 1:nFM)
</pre>
<p><code>G0</code> [m] and <code>scale</code> depend on the geometry only, so all substances share one <code>ParabolicFluxLine</code> per row of volumes. With <code>D_ab</code> in m2/s and <code>C</code> in mol/m3 the flow rate is in mol/s.</p>
<h4>Meaning of the concentrations</h4>
<ul>
<li>The concentration of a volume is its average, except that of an end volume whose state a port exposes, which is the concentration at the face. A warning says when a face with area has such a state: it is less accurate next to convection.</li>
<li>At a port without an exposed state, the port concentration is the one at the surface.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>In steady state, with a constant diffusion coefficient and without a source, the flow rate through a plane, cylinder or sphere layer is exact.</li>
<li>The substances do not affect each other, and there is no diffusion driven by temperature.</li>
<li>Use at least three volumes in a direction, above all with a state on a face.</li>
<li>The other limits are those of <code>ParabolicFlux</code>: inner faces only for a step between volumes, a cost that grows with the square of the number of steps in a line, use exactly 0 for the inner radius of a solid rod, no concentration held at a face of zero area, and a geometry that changes in time is exact only if the wall keeps its shape, and wrong without a message if the shape changes basically.</li>
<li>The flow model needs <code>faceAreas</code>, <code>dlengths</code> and <code>Vs</code>. <code>HMTransfer_3D</code> gives them; without them the run stops with a message.</li>
<li><code>adiabaticDims</code> sets the flow rates of a dimension to zero. Its matrices are still found, so its shape inputs are still needed.</li>
</ul>
</html>"));
end ParabolicFluxMass;
