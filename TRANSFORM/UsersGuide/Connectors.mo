within TRANSFORM.UsersGuide;
model Connectors "Look and use of the ports"
  extends Modelica.Icons.Information;
  annotation (Documentation(info="<html>
<p>For connectors which contain both flow and non-flow components, the TRANSFORM library adopts a default GUI structure to help guide the user on what, generally, should and should not be connected.</p>
<p>The table below presents examples of flow, non-flow, and stream variables. Typically, flow variables contain the suffix of &quot;_flow&quot; as an identifier.</p>
<h4>Table 1. Examples of Connector Variables</h4>
<table cellspacing=\"0\" cellpadding=\"2\" border=\"1\" width=\"20%\"><tr>
<td><p>Connector</p></td>
<td><p>Flow</p></td>
<td><p>Non-Flow</p></td>
<td><p>Stream</p></td>
</tr>
<tr>
<td><p>Fluid</p></td>
<td><p>m_flow</p></td>
<td><p>p</p></td>
<td><p>h, Xi, C</p></td>
</tr>
<tr>
<td><p>Heat Transfer</p></td>
<td><p>Q_flow</p></td>
<td><p>T</p></td>
<td><p>N/A</p></td>
</tr>
<tr>
<td><p>Mass Transfer</p></td>
<td><p>n_flow</p></td>
<td><p>C</p></td>
<td><p>N/A</p></td>
</tr>
</table>
<p><br><br>Figure 1 shows the look of the ports and the recommended connections. A component that defines a non-flow variable at a port draws it filled white, with the connector color as the outline. A component that defines the flow variable draws it filled with the connector color. Where a parameter can switch a port to define the non-flow variable (for example <code>exposeState_a</code>), the component draws an oval filled white, with a border the color of the connector, behind the connection point while the switch is on. Discretized models are the most common case.</p>
<p>NOTE 1: A port of a discretized model that is an array or a matrix usually looks like a single port. When you draw a connection to it, the tool asks which elements to connect. You can also write the connection in the text of the model.</p>
<p>NOTE 2: The recommended connections are guidelines. Take the first of them seriously: two white ports joined directly both define the same non-flow variable, so the model may not translate or the tool has to couple the two states. Two filled ports joined directly are less of a problem: the variable at the connection then follows from the balance of the flows, which can add an equation system to solve.</p>
<p><br><img src=\"modelica://TRANSFORM/Resources/Images/Information/Connectors_flowAndnonflow.jpg\"/></p>
<h4>Figure 1. The look of the ports and the recommended connections</h4>
</html>"));
end Connectors;
