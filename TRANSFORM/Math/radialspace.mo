within TRANSFORM.Math;
function radialspace "Equal volume radial spacing"
  input Real r_inner "Inner radius";
  input Real r_outer "Outer radius";
  input Integer n "# of spacings";
  output Real rs[n] "points";
algorithm
  rs[1] :=r_inner;
  for i in 2:n loop
    rs[i] :=sqrt((r_outer^2 - r_inner^2)/(n-1) + rs[i - 1]^2);
  end for;
  annotation (Documentation(info="<html>
<p>Radii from <code>r_inner</code> to <code>r_outer</code> with equal areas between neighbors, so that rings of the same height have the same volume.</p>
<pre>rs[i]^2 = r_inner^2 + (i - 1)/(n - 1)*(r_outer^2 - r_inner^2)</pre>
<p>For example, <code>radialspace(0,1,5) = {0,0.5,0.707,0.866,1}</code>.</p>
<h4>Assumptions and limits</h4>
<ul>
<li><code>n</code> is the number of radii, which is one more than the number of rings, and at least 2.</li>
</ul>
</html>"));
end radialspace;
