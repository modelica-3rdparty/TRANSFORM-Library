within TRANSFORM.Fluid;
package Sensors "Ideal sensors of fluid properties and flow rates"
  extends TRANSFORM.Icons.SensorsPackage;

  annotation (preferredView="info", Documentation(info="<html>
<p>Ideal sensors for fluid properties and flow rates: they add no volume and no pressure loss and do not change the fluid. The output follows the fluid without delay; for the time constant of a real instrument, pass it through a first order block such as <code>Modelica.Blocks.Continuous.FirstOrder</code>.</p>
<h4>Choosing</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Kind</th><th>What it shows</th></tr>
<tr><td>One port, such as <a href=\"modelica://TRANSFORM.Fluid.Sensors.Temperature\">Temperature</a></td><td>Attached to a connection; no other connection has to be broken. It shows the fluid that arrives at that connection, as a mixture if it arrives from several sides. The value can jump when the flow reverses</td></tr>
<tr><td>Two port, such as <a href=\"modelica://TRANSFORM.Fluid.Sensors.TemperatureTwoPort\">TemperatureTwoPort</a></td><td>In the line between two components. It shows the fluid that passes, and changes smoothly between the fluids of the two sides when the flow is within <code>m_flow_small</code> of zero</td></tr>
<tr><td>Relative, such as <a href=\"modelica://TRANSFORM.Fluid.Sensors.RelativePressure\">RelativePressure</a></td><td>In parallel with a component. It shows the difference between two connections; no fluid passes through it</td></tr>
</table>
<ul>
<li>With <code>allowFlowReversal = false</code> a two port sensor always shows the fluid that comes from <code>port_a</code>.</li>
<li>The icon may show another unit than the output: <code>iconUnit</code> changes only the number on the icon. The output is in SI units.</li>
</ul>
</html>", revisions="<html>
<ul>
<li><i>22 Dec 2008</i>
    by R;uumldiger Franke<br>
    <ul>
    <li>flow sensors based on Interfaces.PartialTwoPort</li>
    <li>adapted docu to stream connectors, i.e., less need for two port sensors</li>
    </ul>
<li><i>4 Dec 2008</i>
    by Michael Wetter<br>
       included sensors for trace substance</li>
<li><i>31 Oct 2007</i>
    by Carsten Heinrich<br>
       updated sensor models, included one and two port sensors for thermodynamic state variables</li>
</ul>
</html>"));
end Sensors;
