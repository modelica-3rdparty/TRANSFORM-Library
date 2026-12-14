within TRANSFORM.Examples;
package SupercriticalCO2
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>Run <code>Examples.SCO2Loop</code>: a test loop in which carbon dioxide is pumped through three recuperators, an auxiliary heater and a heat exchanger heated by salt, then back through the recuperators and two coolers.</p>
<p>It is not a power cycle: there is no turbine or compressor. The pump gives a set mass flow rate. The auxiliary heater and the coolers are heat flows that a controller sets to reach a temperature, not heat exchanger models.</p>
<p>The other two examples write out properties of the fluids. The loop and the carbon dioxide properties need the ExternalMedia library.</p>
</html>"));
end SupercriticalCO2;
