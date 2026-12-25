within TRANSFORM.UsersGuide;
model UnitTesting "Unit Testing Guide"
  extends Modelica.Icons.Information;
  annotation (Documentation(info="<html>
<p>A test of the library is a model that runs by itself and names the values that show whether it still gives the right answer. Many tests are examples of this library; the others, and the reference results of all of them, are in a separate repository, <a href=\"https://github.com/WyrdLab/TRANSFORM-UnitTests\">TRANSFORM-UnitTests</a>; they are run and compared with the references by the <a href=\"https://github.com/WyrdLab/DynamicSystemsTestingFramework\">Dynamic Systems Testing Framework</a>.</p>
<h4>What makes a model a test</h4>
<ul>
<li>It extends <a href=\"modelica://TRANSFORM.Icons.Example\">Icons.Example</a> and runs without further settings. A new test has an <code>experiment</code> annotation with its stop time and tolerance.</li>
<li>It contains one <a href=\"modelica://TRANSFORM.Utilities.ErrorAnalysis.UnitTests\">Utilities.ErrorAnalysis.UnitTests</a> with the name <code>unitTests</code>. The values to compare are the elements of <code>x</code>, and <code>n</code> is their number.</li>
</ul>
<pre>TRANSFORM.Utilities.ErrorAnalysis.UnitTests unitTests(n=2, x={pipe.port_b.m_flow, volume.medium.T});</pre>
<h4>Choosing the values</h4>
<ul>
<li>Take the few values that would change if the tested class were wrong. A value that a boundary condition fixes shows nothing.</li>
<li>Where an exact solution, a hand calculation or a published value exists, compare with that. A comparison with an earlier run only shows that nothing changed.</li>
</ul>
<h4>Where a new test goes</h4>
<ul>
<li>A new test goes into the library <code>TRANSFORMTest</code> of the test repository, which also describes how to run the tests. An example of this library is a test as soon as it contains a <code>unitTests</code> block.</li>
</ul>
</html>"));
end UnitTesting;
