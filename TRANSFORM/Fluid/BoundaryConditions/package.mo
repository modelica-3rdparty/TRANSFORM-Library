within TRANSFORM.Fluid;
package BoundaryConditions "Boundaries that set the pressure or the mass flow of a fluid"
  extends TRANSFORM.Icons.SourcesPackage;

  annotation (Documentation(info="<html>
<p>Ends of a fluid system: they supply or take up any amount of fluid at set conditions.</p>
<ul>
<li>The temperature or enthalpy, the composition and the trace substances are those of the fluid that leaves the boundary. They have no effect while fluid flows into the boundary. Exception: a <code>FixedBoundary</code> with a given density calculates its pressure from them.</li>
<li>Connect a pressure boundary to a component that determines the flow, such as a resistance, and a mass flow source to one that determines the pressure. Two pressure boundaries, or two mass flow sources, connected directly to each other do not translate. <a href=\"modelica://TRANSFORM.UsersGuide.Connectors\">Connectors</a> shows how the ports tell which is which.</li>
</ul>
<h4>Choosing</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Class</th><th>Sets</th></tr>
<tr><td><a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.Boundary_pT\">Boundary_pT</a>, <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.Boundary_ph\">Boundary_ph</a>, <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.Boundary_px\">Boundary_px</a></td><td>The pressure, constant or from a signal. The flow follows from the connected system</td></tr>
<tr><td><a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.FixedBoundary\">FixedBoundary</a></td><td>The pressure or the density, as constants only</td></tr>
<tr><td><a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_T\">MassFlowSource_T</a>, <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h\">MassFlowSource_h</a>, <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_x\">MassFlowSource_x</a></td><td>The mass flow, constant or from a signal. The pressure is that of the connected component. With a negative flow it is a sink</td></tr>
</table>
<p>Pressure and temperature do not fix the state of a boiling fluid. For a mixture of liquid and vapor, use the classes that set the enthalpy, <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.Boundary_ph\">Boundary_ph</a> and <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_h\">MassFlowSource_h</a>, or the vapor quality, <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.Boundary_px\">Boundary_px</a> and <a href=\"modelica://TRANSFORM.Fluid.BoundaryConditions.MassFlowSource_x\">MassFlowSource_x</a>.</p>
</html>"));
end BoundaryConditions;
