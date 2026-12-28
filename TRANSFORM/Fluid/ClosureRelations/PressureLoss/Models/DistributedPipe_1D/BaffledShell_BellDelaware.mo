within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
model BaffledShell_BellDelaware "Single Phase | Baffled Shell Side | Bell-Delaware Method (VDI Heat Atlas)"
  extends PartialSinglePhase;
  import TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide;
  parameter TRANSFORM.Fluid.ClosureRelations.Geometry.Records.BaffledShell shell "Shell, baffles and tubes";
  TRANSFORM.Fluid.ClosureRelations.Geometry.Models.BaffledShell_Sizes shellSizes(final shell=shell) "Derived sizes and checks";
  SI.ReynoldsNumber Res_cross[nFM] "Reynolds number between the tubes, central cross flow, based on d_o";
  SI.PressureDifference[nFM] dps_f "Frictional pressure drop";
  SI.PressureDifference[nFM] dps_g "Gravitational pressure drop";
protected
  SItf.NonDim shares[nFM] = dlengths/sum(dlengths) "Share of each flow segment in the length of the shell";
  SI.DynamicViscosity mus_wall[nFM + 1] "Viscosity at the wall temperature";
  // Weight of the volume at the port a side in the upstream properties; the switch at zero flow is smooth
  Real weights_a[nFM] "= 1 for flow from a to b, 0 for flow from b to a";
  SI.Density ds[nFM] "Upstream density";
  SI.DynamicViscosity mus[nFM] "Upstream viscosity";
  SI.DynamicViscosity mus_w[nFM] "Upstream viscosity at the wall temperature";
equation
  dps_fg = dps_f + dps_g;
  for i in 1:nFM + 1 loop
    // A medium of fixed composition (nXi = 0) need not have the function massFraction
    if Medium.nXi == 0 then
      mus_wall[i] = Medium.dynamicViscosity(Medium.setState_pTX(
        mediaProps[i].p,
        if Medium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(mediaProps[i].p, Ts_wall[i], true) else Ts_wall[i],
        Medium.X_default));
    else
      mus_wall[i] = Medium.dynamicViscosity(Medium.setState_pTX(
        mediaProps[i].p,
        if Medium.mediumName == "R134a_ph" then TRANSFORM.HeatAndMassTransfer.ClosureRelations.HeatTransfer.Functions.propertyTemperature(mediaProps[i].p, Ts_wall[i], true) else Ts_wall[i],
        Medium.massFraction(states[i])));
    end if;
  end for;
  for i in 1:nFM loop
    // Mean density, so that the static head does not switch with the flow direction
    dps_g[i] = g_n*dheights[i]*0.5*(mediaProps[i].d + mediaProps[i + 1].d);
    weights_a[i] = if from_dp then TRANSFORM.Math.spliceTanh(1, 0, dps_f[i], dp_small/nFM) else TRANSFORM.Math.spliceTanh(1, 0, m_flows[i], m_flow_small);
    ds[i] = weights_a[i]*mediaProps[i].d + (1 - weights_a[i])*mediaProps[i + 1].d;
    mus[i] = weights_a[i]*mediaProps[i].mu + (1 - weights_a[i])*mediaProps[i + 1].mu;
    mus_w[i] = weights_a[i]*mus_wall[i] + (1 - weights_a[i])*mus_wall[i + 1];
    Res_cross[i] = abs(m_flows[i])*shell.d_o/(shellSizes.crossArea_cross*mus[i]);
    if from_dp then
      m_flows[i] = BellDelawareSTHX_ShellSide.m_flow_of_dp(shell, ds[i], mus[i], mus_w[i], dps_f[i]/shares[i]);
    else
      dps_f[i] = shares[i]*BellDelawareSTHX_ShellSide.dp_of_m_flow(shell, ds[i], mus[i], mus_w[i], m_flows[i]);
    end if;
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Pressure loss of the shell side of a shell-and-tube heat exchanger with single-segmental baffles, with static head, by the Bell-Delaware method in the form of Gaddis and Gnielinski [Gaddis2010]. Choose it as <code>FlowModel_shell</code> of <code>GenericDistributed_HX</code>, together with the heat transfer model of the same name.</p>
<h4>Equations</h4>
<p>The friction loss of the whole shell is the sum over its parts:</p>
<p><code>dp = (nBaffles - 1)*dp_CentralCross + dp_EndCross_a + dp_EndCross_b + nBaffles*dp_Window + dp_Nozzle_a + dp_Nozzle_b</code></p>
<p>Each flow segment takes the share of this loss that it has in the length of the shell, at its own properties and flow. The number of volumes need not follow the baffles, but the heat flow depends on it, as in every heat exchanger divided along its length. The equations of the parts are those of the functions in <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide\">BellDelawareSTHX_ShellSide</a>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li>Single-phase flow, one shell pass. The stated uncertainty is +/- 35 % in this range [Gaddis2010, pp. 1092-1105]:
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td>Quantity</td><td>Range</td></tr>
<tr><td><code>Res_cross</code></td><td>1 to 5e4</td></tr>
<tr><td>Prandtl number</td><td>3 to 1e3</td></tr>
<tr><td><code>S/D_i</code></td><td>0.2 to 1</td></tr>
<tr><td><code>H/D_i</code></td><td>0.15 to 0.4</td></tr>
<tr><td>Tube pitch over <code>d_o</code></td><td>1.2 to 2</td></tr>
<tr><td><code>D_i/d_o</code></td><td>above 10</td></tr>
<tr><td>Bypass area ratio <code>R_B</code></td><td>at most 0.5</td></tr>
</table></li>
<li>For a shell of 200 mm with 85 tubes, cooled water and 9 baffles, the method gives about 20 % less than the measured pressure loss, most of which is in the nozzles [Cieslinski2026].</li>
<li>The two worked examples of the VDI Heat Atlas were not confirmed from the book.</li>
<li>The loss of single windows and baffle spaces, and that of the nozzles at their place, is not resolved: it is spread over the length.</li>
<li>Tube passes are out of scope: <code>GenericDistributed_HX</code> has one tube pass.</li>
</ul>
<h4>Use</h4>
<ul>
<li>Enter the dimensions once in a <code>BaffledShell</code> record and give it as <code>shell</code> to this model and to the heat transfer model.</li>
<li>Use <code>ShellAndTubeHX</code> as geometry. The fluid held in the shell and the area of the tubes come from it, not from the record.</li>
<li><code>Res</code> belongs to a flow along the tubes; <code>Res_cross</code> is the one of the method.</li>
</ul>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
<p>[Cieslinski2026] Cieslinski, J. T. et al. <i>Heat Transfer and Pressure Drop in a Shell-and-Tube Heat Exchanger with Segmental Baffles</i>. Energies 19(7), 1760, 2026. https://doi.org/10.3390/en19071760</p>
<p>Equations, use, example and checks: <a href=\"https://wyrdlab.github.io/TRANSFORM-Library/Fluid/ClosureRelations/PressureLoss/Models/DistributedPipe_1D/BaffledShell_BellDelaware.html\">Pressure loss in a shell with baffles, Bell-Delaware</a> (web page).</p>
</html>"));
end BaffledShell_BellDelaware;
