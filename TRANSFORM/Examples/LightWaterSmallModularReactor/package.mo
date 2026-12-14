within TRANSFORM.Examples;
package LightWaterSmallModularReactor "Light water small modular reactor based on the IRIS design"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p><code>IRIS</code> is a pressurized water reactor with core, pressurizer, pumps and steam generator in one vessel. The steam forms in the tubes of the steam generator.</p>
<p>Run <code>Examples.IRIS_Default_Teststandalone</code>, which sets the feedwater flow and the steam pressure.</p>
<p>The default control system <code>CS_Default</code> holds every actuator constant. <code>CS_Tavg_CR_P_withLag</code> controls power, temperature and pressure; select it as <code>CS</code>.</p>
</html>"));
end LightWaterSmallModularReactor;
