within TRANSFORM.Nuclear.ReactorKinetics.Data.PrecursorGroups;
record precursorGroups_6_FLiBeFueledSalt "6 groups | FLiBe fuel salt, longest-lived first"
  extends PartialPrecursorGroup(
  extraPropertiesNames=TRANSFORM.Utilities.Strings.fillNumString(6,"PreGroup"),
  C_nominal=fill(1e14, nC),
  lambdas={0.0125,0.0318,0.109,0.317,1.35,8.64},
  alphas={0.0320,0.1664,0.1613,0.4596,0.1335,0.0472},
  Beta=0.0065);
  annotation (defaultComponentName="data",
    Icon(coordinateSystem(preserveAspectRatio=false)),
    Diagram(coordinateSystem(preserveAspectRatio=false)),
    Documentation(info="<html>
<p>Six groups of delayed neutrons from fission of U-235, the longest-lived first, with <code>Beta = 0.0065</code>. Shares and decay constants are those of ENDF/B-VII.0 [Zhou2015].</p>
<h4>Assumptions and limits</h4>
<ul>
<li>The name says fuel salt, but nothing here depends on the salt. For U-233 or plutonium the shares, the decay constants and <code>Beta</code> differ.</li>
<li>Fuel that flows loses precursors which decay outside the core. The models of flowing fuel calculate this loss; do not lower <code>Beta</code> for it as well.</li>
<li>Codes and other records often list the shortest-lived group first. Changes of single groups follow the order of this record.</li>
</ul>
<h4>References</h4>
<p>[Zhou2015] Zhou, H. et al. <i>Measurements of effective delayed neutron fraction in a fast neutron reactor using the perturbation method</i>. arXiv:1510.06276, 2015.</p>
</html>"));
end precursorGroups_6_FLiBeFueledSalt;
