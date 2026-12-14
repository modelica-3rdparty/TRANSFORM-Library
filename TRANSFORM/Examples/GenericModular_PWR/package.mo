within TRANSFORM.Examples;
package GenericModular_PWR
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>Primary loop of a small modular pressurized water reactor: core, hot leg, pressurizer, steam generator, cold leg and pump.</p>
<p>Open <code>GenericModule</code> first. Run <code>Examples.Test</code>, which sets the pressures on the steam side, or <code>Examples.Test2</code>, which has these boundaries inside the model.</p>
<p>The default control system <code>CS_Dummy</code> only holds the control rod reactivity and the steam flow constant. Redeclare <code>CS</code> with <code>CS_SteadyState</code> or <code>CS_LoadFollow</code> to control the power.</p>
<p>The primary pump gives a set mass flow rate. Many values in <code>Data</code> are estimates scaled from other plants.</p>
</html>"));
end GenericModular_PWR;
