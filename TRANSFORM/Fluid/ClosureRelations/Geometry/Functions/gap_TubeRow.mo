within TRANSFORM.Fluid.ClosureRelations.Geometry.Functions;
function gap_TubeRow "Narrowest gap between neighboring tubes of a bundle in cross flow"
  extends TRANSFORM.Icons.Function;
  input Boolean toggleStaggered "= true for staggered tubes, false for in-line tubes";
  input SI.Length d_o "Outer diameter of tubes";
  input SI.Length s1 "Tube pitch across the flow";
  input SI.Length s2 "Tube pitch along the flow";
  output SI.Length e "Gap of one tube pitch that the flow passes";
algorithm
  e := if toggleStaggered and s2/d_o < 0.5*sqrt(2*s1/d_o + 1) then sqrt((s1/2)^2 + s2^2) - d_o else s1 - d_o;
  assert(e > 0, "Baffled shell: the tubes touch or overlap. Set s1 and s2 so that the distance between tube centers is larger than d_o.");
  annotation (Documentation(info="<html>
<p>Gap between two neighboring tubes that limits the flow across a tube bundle: the one between two tubes of a row, <code>s1 - d_o</code>, or, for staggered tubes whose rows are close together, the one to a tube of the next row, <code>sqrt((s1/2)^2 + s2^2) - d_o</code>. The second applies for <code>s2/d_o &lt; 0.5*sqrt(2*s1/d_o + 1)</code>, where two such gaps are narrower than one in the row [Gaddis2010, pp. 1092-1105].</p>
<h4>References</h4>
<p>[Gaddis2010] Gaddis, E. S. and Gnielinski, V. In: <i>VDI Heat Atlas</i>, 2nd edition, 2010.</p>
</html>"));
end gap_TubeRow;
