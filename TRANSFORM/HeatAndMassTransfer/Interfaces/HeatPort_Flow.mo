within TRANSFORM.HeatAndMassTransfer.Interfaces;
connector HeatPort_Flow
  "Generic connector for defined flow variable (e.g., heat flow rate - Q_flow)"
  extends HeatPort;
  annotation(defaultComponentName = "port_a",
    Documentation(info="<html>
<p>Place it in a component that sets <code>Q_flow</code> at the port; <code>HeatPort_State</code> is for one that sets <code>T</code>. The two have the same variables and differ only in the icon, which is a guide for the user of the component and not a check; <code>UsersGuide.Connectors</code> shows how to connect them.</p>
</html>"), Icon(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},{
            100,100}}), graphics={Rectangle(
          extent={{40,20},{80,-20}},
          lineColor={191,0,0},
          fillColor={191,0,0},
          fillPattern=FillPattern.Solid),
                                  Rectangle(
          extent={{-100,100},{100,-100}},
          lineColor={191,0,0},
          fillColor={191,0,0},
          fillPattern=FillPattern.Solid)}),
    Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-100,-100},
            {100,100}}), graphics={Rectangle(
          extent={{-40,40},{40,-40}},
          lineColor={191,0,0},
          fillColor={191,0,0},
          fillPattern=FillPattern.Solid), Text(extent={{-150,110},{150,50}},
            textString="%name")}));
end HeatPort_Flow;
