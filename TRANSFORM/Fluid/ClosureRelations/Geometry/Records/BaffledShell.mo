within TRANSFORM.Fluid.ClosureRelations.Geometry.Records;
record BaffledShell "Shell side of a shell-and-tube heat exchanger with single-segmental baffles"
  extends TRANSFORM.Icons.Record;
  // Shell and baffles
  SI.Length D_i(min=0) "Inside shell diameter" annotation (Dialog(group="Shell and Baffles"));
  SI.Length D_l(min=0) "Baffle diameter" annotation (Dialog(group="Shell and Baffles"));
  SI.Length H(min=0) "Height of baffle cut" annotation (Dialog(group="Shell and Baffles"));
  Integer nBaffles(min=1) "# of baffles" annotation (Dialog(group="Shell and Baffles"));
  SI.Length S(min=0) "Distance between baffles" annotation (Dialog(group="Shell and Baffles"));
  SI.Length S_E_a(min=0) "Distance between tube sheet and first baffle at port a" annotation (Dialog(group="Shell and Baffles"));
  SI.Length S_E_b(min=0)=S_E_a "Distance between tube sheet and last baffle at port b" annotation (Dialog(group="Shell and Baffles"));
  Real n_s(min=0)=0 "# of pairs of sealing strips" annotation (Dialog(group="Shell and Baffles"));
  // Tubes
  Boolean toggleStaggered=true "= true for staggered tubes, false for in-line tubes" annotation (Dialog(group="Tubes"));
  SI.Length d_o(min=0) "Outer diameter of tubes" annotation (Dialog(group="Tubes"));
  SI.Length d_B(min=0) "Diameter of tube holes in the baffles" annotation (Dialog(group="Tubes"));
  SI.Length s1(min=0) "Tube pitch parallel to the baffle edge" annotation (Dialog(group="Tubes"));
  SI.Length s2(min=0) "Tube pitch perpendicular to the baffle edge" annotation (Dialog(group="Tubes"));
  Real n_T(min=0) "Total # of tubes, blind and support tubes included" annotation (Dialog(group="Tubes"));
  Real n_W(min=0) "# of tubes in both windows, upper plus lower" annotation (Dialog(group="Tubes"));
  // Tube bundle
  SI.Length DB(min=0) "Diameter of circle around the tubes between adjacent baffle edges" annotation (Dialog(group="Tube Bundle"));
  SI.Length D_BE(min=0)=DB "Diameter of circle around all tubes" annotation (Dialog(group="Tube Bundle"));
  SI.Length e1(min=0) "Gap between outermost tube and shell at the center line" annotation (Dialog(group="Tube Bundle"));
  Real nes(min=0) "# of gaps between neighboring tubes along the center line" annotation (Dialog(group="Tube Bundle"));
  Real n_MR(min=0) "# of tube rows crossed between adjacent baffle edges" annotation (Dialog(group="Tube Bundle"));
  Real n_MRE(min=0) "# of tube rows crossed between tube sheet and next baffle" annotation (Dialog(group="Tube Bundle"));
  Real n_RW(min=0) "# of tube rows in one window" annotation (Dialog(group="Tube Bundle"));
  // Nozzles
  SI.Length d_N_a(min=0) "Nozzle diameter at port a, 0 for no nozzle loss" annotation (Dialog(group="Nozzles"));
  SI.Length d_N_b(min=0)=d_N_a "Nozzle diameter at port b, 0 for no nozzle loss" annotation (Dialog(group="Nozzles"));
  annotation (defaultComponentName="shell", Documentation(info="<html>
<p>Dimensions and counts of a baffled shell, for the closure models <code>BaffledShell_BellDelaware</code> of heat transfer and pressure loss. Enter it once and give the same record to both. The names are those of the figures on the page of <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.HeatExchangers.BellDelawareSTHX_ShellSide\">BellDelawareSTHX_ShellSide</a>, which also shows how to count the rows and gaps for three tube layouts.</p>
<h4>Use</h4>
<ul>
<li><code>n_MR</code>, <code>n_MRE</code> and <code>n_RW</code> may be averages, e.g., 15.5.</li>
<li>For staggered tubes with <code>s2/d_o &lt; 0.5*sqrt(2*s1/d_o + 1)</code>, the narrowest gap is the one to the next row: <code>nes</code> counts the gaps along that zigzag line.</li>
<li>The geometry of the heat exchanger is a separate entry. With <code>ShellAndTubeHX</code>, <code>D_o_shell</code> is <code>D_i</code>, <code>nTubes</code> is <code>n_T</code> without the blind tubes, and <code>length_shell</code> is <code>S_E_a + (nBaffles - 1)*S + S_E_b</code> plus the thickness of the baffles.</li>
</ul>
</html>"));
end BaffledShell;
