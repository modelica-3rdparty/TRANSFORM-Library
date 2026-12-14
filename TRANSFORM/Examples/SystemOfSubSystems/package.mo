within TRANSFORM.Examples;
package SystemOfSubSystems "Example of template approach for an overall system with multiple subsystem categories"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>Shows how subsystems of a plant share one signal bus. Each kind of subsystem has its own package; here only <code>PHS</code> (primary heat system) is filled, with the small modular reactor of <code>LightWaterSmallModularReactor</code>.</p>
<p>Run <code>PHS.Examples.IRIS_Default_Test</code>. To add a subsystem of your own, start from <code>Templates.System_Category</code>.</p>
</html>"));
end SystemOfSubSystems;
