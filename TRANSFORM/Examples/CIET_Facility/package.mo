within TRANSFORM.Examples;
package CIET_Facility "Compact Integral Effects Test Loop - UC Berkeley"
  extends TRANSFORM.Icons.ExamplesPackage;
  annotation (Documentation(info="<html>
<p>A closed loop of pipes filled with Dowtherm A, with a heater, an air-cooled heat exchanger, a pump and an expansion tank.</p>
<p>Run <code>Examples.CIET_nureth</code>; its page gives the source. <code>Examples.CIET_initial</code> is an earlier version. The pipe dimensions and start values are in <code>Data</code>.</p>
<p>Simplifications: the pump gives a set mass flow rate. The cooler is a constant heat transfer coefficient to a fixed air temperature, not a model of the fan. The pipes lose heat through wall and insulation to a fixed room temperature.</p>
</html>"));
end CIET_Facility;
