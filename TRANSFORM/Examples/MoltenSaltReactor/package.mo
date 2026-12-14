within TRANSFORM.Examples;
package MoltenSaltReactor
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p><code>MSDR_noBOP</code> is a molten salt reactor: a graphite-moderated core, a fuel salt loop, a coolant salt loop, a drain tank, an off-gas system and decay heat removal. Run this model.</p>
<p>It has no steam cycle: the steam side of the second heat exchanger is a set flow and a set pressure. <code>Components.BOP</code>, <code>BOP2</code> and <code>BOP3</code> are steam cycles that are not connected to it.</p>
<p>The salt pumps give a set mass flow rate. Static head in the loops is off by default; set <code>toggleStaticHead</code> = 1 to include it.</p>
</html>"));
end MoltenSaltReactor;
