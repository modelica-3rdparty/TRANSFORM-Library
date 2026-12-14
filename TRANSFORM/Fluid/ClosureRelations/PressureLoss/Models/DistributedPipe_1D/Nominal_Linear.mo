within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D;
model Nominal_Linear "Single Phase | Linear Friction | Nominal dp and m_flow"
  extends PartialSinglePhase;
  parameter SI.AbsolutePressure dp_nominal=1 "Friction pressure drop of the whole pipe at m_flow_nominal";
  parameter SI.MassFlowRate m_flow_nominal=1 "Mass flow rate of one pipe at dp_nominal";
  SI.Pressure[nFM] dps_f "Frictional pressure drop";
  SI.Pressure[nFM] dps_g "Gravitational pressure drop";
equation
  dps_fg = dps_f + dps_g;
  for i in 1:nFM loop
    dps_f[i] =dp_nominal/m_flow_nominal/nFM*m_flows[i];
    dps_g[i] =g_n*dheights[i]*0.5*(Medium.density(states[i]) + Medium.density(
      states[i + 1]));
  end for;
  annotation (Icon(coordinateSystem(preserveAspectRatio=false)), Diagram(
        coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Friction proportional to the mass flow rate, through one point given by <code>dp_nominal</code> and <code>m_flow_nominal</code>, with static head. <code>dp_nominal</code> does not include static head, and each flow segment gets the same share of it, whatever its length.</p>
</html>"));
end Nominal_Linear;
