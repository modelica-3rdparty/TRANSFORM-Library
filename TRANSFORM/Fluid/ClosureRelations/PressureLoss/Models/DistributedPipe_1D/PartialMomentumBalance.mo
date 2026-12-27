within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
partial model PartialMomentumBalance "Base pipe flow model with momentum balance"
  import Modelica.Fluid.Types.Dynamics;
  extends PartialDistributedStaggeredFlow;
  input SItf.NonDim Ks_ab[nFM]=fill(0, nFM)
    "Minor loss coefficients for flow from a to b"
    annotation (Dialog(group="Inputs"));
  input SItf.NonDim Ks_ba[nFM]=fill(0, nFM)
    "Minor loss coefficients for flow from b to a"
    annotation (Dialog(group="Inputs"));
//   input SI.PressureDifference dps_add_ab[nFM]=fill(0, nFM)
//     "Additional pressure losses. Flow in direction a -> b"
//     annotation (Dialog(group="Inputs"));
//   input SI.PressureDifference dps_add_ba[nFM]=fill(0, nFM)
//     "Additional pressure losses. Flow in direction b -> a"
//     annotation (Dialog(group="Inputs"));
  parameter Boolean use_I_flows=momentumDynamics <> Dynamics.SteadyState
    "= true to consider differences in flow of momentum through boundaries"
    annotation (Dialog(tab="Advanced"), Evaluate=true);
  parameter SI.Time taus[2]={0.01,0.01} "Deprecated: not used, removed in 2.0.0"
    annotation (Dialog(tab="Advanced"));
protected
  constant SI.PressureDifference dp_K_small=1 "Minor losses well below this are linear in the flow";
public
  // Source terms and forces to be defined by an extending model (zero if not used)
  SI.Force[nFM] I_flows "Flow of momentum across boundaries";
  SI.Force[nFM] Fs_p "Pressure forces";
  SI.Force[nFM] Fs_fg "Friction and gravity forces";
  SI.Pressure[nFM] dps_fg(start=dps_start) "Pressure drop from friction and static head";
  SI.PressureDifference dps_K[nFM] "Pressure drop from minor losses";
  record LossOutput "Deprecated: use dps_K"
    SI.PressureDifference y "Pressure drop from minor losses";
  end LossOutput;
  LossOutput firstOrder_dps_K[nFM](y=dps_K) "Deprecated: use dps_K, removed in 2.0.0";
//   SI.PressureDifference dps_add[nFM] "Minor additional pressure losses";
//   Modelica.Blocks.Continuous.FirstOrder firstOrder_dps_add[nFM](
//     each initType=Modelica.Blocks.Types.Init.InitialOutput,
//     each y_start=0,
//     each T=taus[2])
//     annotation (Placement(transformation(extent={{-80,-90},{-60,-70}})));
equation
  Ibs = I_flows - Fs_p - Fs_fg;
  if use_I_flows then
    // Left out of the simplified start problem: with a light gas the balance has a second solution near the speed of sound
    I_flows = {homotopy(actual=crossAreas[i]*ds_flux[i]*vs[i]*vs[i] - crossAreas[
      i + 1]*ds_flux[i + 1]*vs[i + 1]*vs[i + 1] + Fs_side[i], simplified=0) for i in 1:nFM};
  else
    I_flows = zeros(nFM);
  end if;
  Fs_p = {0.5*(crossAreas[i] + crossAreas[i + 1])*(Medium.pressure(states[i+1]) -
    Medium.pressure(states[i])) for i in 1:nFM};
  Fs_fg = {(dps_fg[i] + dps_K[i])*0.5*(crossAreas[i] + crossAreas[i + 1]) for i in 1:nFM};
  // K*m_flow^2/(2*d*A^2) of the upstream side, smooth through zero flow. The band is a pressure drop (K*d*v^2 = dp_K_small),
  // the same for every fluid, pipe size and coefficient: with a band in kg/s, m/s or d*v^2, or a narrower one, the
  // solvers stall in some pipes when the flow comes to rest. Ks_ab and Ks_ba stay plain
  // factors (not arguments of a function such as regSquare2), so that the losses drop out of the equations when they
  // are zero: otherwise the tools solve a nonlinear equation for every segment of every pipe.
  dps_K = {(Ks_ab[i]/(Medium.density(states[i])*crossAreas[i]^2)*(m_flows[i]*sqrt(m_flows[i]^2
     + Medium.density(states[i])*crossAreas[i]^2*dp_K_small/(noEvent(abs(Ks_ab[i])) + 0.01)) + m_flows[i]^2)
     + Ks_ba[i]/(Medium.density(states[i + 1])*crossAreas[i + 1]^2)*(m_flows[i]*sqrt(m_flows[i]^2
     + Medium.density(states[i + 1])*crossAreas[i + 1]^2*dp_K_small/(noEvent(abs(Ks_ba[i])) + 0.01)) - m_flows[i]^2))/4 for i in 1:nFM};
//    dps_add = {noEvent(if m_flows[i] > 0 then dps_add_ab[i] else dps_add_ba[i]) for i in 1:nFM};
//    firstOrder_dps_add[:].u = dps_add;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Base of the pipe flow models: the momentum balance between two neighboring volumes, with pressure, friction, static head, minor losses and the momentum carried by the flow. An extending model gives friction and static head together as <code>dps_fg</code>.</p><h4>Use</h4><ul><li><code>Ks_ab</code> and <code>Ks_ba</code> refer to the velocity of the flow of the segment in the cross section of the volume it leaves (upstream).</li><li>The minor loss of a segment is <code>K*m_flow^2/(2*d*A^2)</code>, with the coefficient, density and area of the upstream side. It is smooth where the flow reverses: losses well below 1 Pa are nearly linear in the flow. This makes the loss of a segment larger than the formula by at most 0.25 Pa, whatever the coefficients. It matters only where a few Pa drive the flow, such as slow natural circulation of a gas.</li><li>If the loss of a segment is about 1000 times its friction or more and the simulation stalls, set <code>from_dp = false</code>.</li><li>If the simulation stalls when the flow comes to rest or turns around, as it can in a boiling pipe, choose the solver Esdirk45a in Dymola. With Dassl a tighter tolerance often does not help. In OpenModelica a tolerance of 1e-6 or less can help.</li><li>With <code>use_I_flows = true</code>, set <code>momentumDynamics = FixedInitial</code> in the pipe if the start pressures are not close to a balance. A steady momentum balance can have no solution while fluid flows in at both ends, and the simulation then stops in the first moments. A pipe with a light gas, one pressure (<code>useLumpedPressure = true</code>) and both ends open between two fixed pressures can run away to a flow near the speed of sound with a steady balance.</li><li><code>taus</code> is not used any more, and <code>firstOrder_dps_K</code> only repeats <code>dps_K</code>.</li></ul>
</html>"));
end PartialMomentumBalance;
