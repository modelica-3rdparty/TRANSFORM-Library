within TRANSFORM.Examples;
package LightWaterReactor_PWR_Westinghouse "Light water reactor based on the Westinghouse 4-Loop PWR"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p><code>NSSS</code> is the steam supply system of a four-loop pressurized water reactor: core, pressurizer, pump, steam generator and steam drum. There is no turbine; the steam side ends at two ports.</p>
<p>Run <code>Examples.NSSS_Test</code>. It uses the control system <code>CS_v2</code>, not the default <code>CS_Default</code>.</p>
<p>Simplifications: the steam generators are one model with a parallel count, not four loops. All pumps give a set mass flow rate. Spray and relief flow of the pressurizer are zero.</p>
</html>"));
end LightWaterReactor_PWR_Westinghouse;
