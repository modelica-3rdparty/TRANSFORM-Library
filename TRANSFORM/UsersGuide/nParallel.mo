within TRANSFORM.UsersGuide;
model nParallel "Identical components in parallel"
  extends Modelica.Icons.Information;
  annotation (Documentation(info="<html>
<p>The parameter <code>nParallel</code> makes one component stand for several identical components in parallel. A component with <code>nParallel</code> = N behaves as N copies side by side, each with the same state.</p>
<p>The flows at the ports (e.g., <code>m_flow</code>, <code>Q_flow</code>) are those of all N components together. Inside, the model divides them by <code>nParallel</code> and solves the balances of one component:</p>
<p><code>port_a.m_flow/nParallel = m_flows[1]</code></p>
<p>So a variable inside the component belongs to one component unless its description says otherwise. For example, <code>pipe.heatTransfer.Q_flows</code> is the heat flow of one pipe, while <code>pipe.heatPorts.Q_flow</code> is that of all pipes together, <code>nParallel</code> times larger.</p>
<p>The models of internal heat and mass generation (e.g., <code>InternalHeatGen</code> of a pipe, <code>InternalHeatModel</code> of a conduction model) get the volumes and areas of all components together and give the generation of all components together. A rate per unit volume, such as <code>q_ppp</code>, therefore holds in every component, and a total, such as <code>Q_gen</code>, is that of all components.</p>
<p>A component connected to the ports sees the totals: size it for all N components, e.g., a heat transfer area <code>nParallel</code> times that of one.</p>
</html>"));
end nParallel;
