within TRANSFORM.Fluid;
package Valves "Components for the regulation and control of fluid flow"
    extends TRANSFORM.Icons.VariantsPackage;

  annotation (Documentation(info="<html>
<h4>Choosing</h4>
<ul>
<li><a href=\"modelica://TRANSFORM.Fluid.Valves.ValveIncompressible\">ValveIncompressible</a>: liquids, and gases with a small pressure drop.</li>
<li><a href=\"modelica://TRANSFORM.Fluid.Valves.ValveCompressible\">ValveCompressible</a> and <a href=\"modelica://TRANSFORM.Fluid.Valves.ValveCompressible2\">ValveCompressible2</a>: gases and steam, with choked flow. They differ in where the critical pressure drop ratio comes from.</li>
<li><a href=\"modelica://TRANSFORM.Fluid.Valves.ValveVaporizing\">ValveVaporizing</a>: liquids that may flash in the valve, with the choked flow this causes.</li>
<li><a href=\"modelica://TRANSFORM.Fluid.Valves.ValveLinear\">ValveLinear</a> and <a href=\"modelica://TRANSFORM.Fluid.Valves.ValveDiscrete\">ValveDiscrete</a>: flow in proportion to the pressure drop, without any fluid property; the first takes an opening, the second is open or closed.</li>
<li><a href=\"modelica://TRANSFORM.Fluid.Valves.CheckValve\">CheckValve</a> and <a href=\"modelica://TRANSFORM.Fluid.Valves.StopValve\">StopValve</a>: only let the flow pass or stop it.</li>
</ul>
<p><a href=\"modelica://TRANSFORM.Fluid.Valves.BaseClasses.PartialValve\">BaseClasses.PartialValve</a> explains the flow coefficients and the opening.</p>
</html>"));
end Valves;
