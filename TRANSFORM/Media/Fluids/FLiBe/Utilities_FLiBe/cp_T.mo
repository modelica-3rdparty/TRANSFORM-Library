within TRANSFORM.Media.Fluids.FLiBe.Utilities_FLiBe;
function cp_T "Specific heat capacity of the salt LiF-BeF2 (FLiBe)"
  input SI.Temperature T "Temperature";
  output SI.SpecificHeatCapacity cp "Specific heat capacity";
algorithm
  // ORNL/TM-2006/12 Derived from Table A. Table 7 gives 2414 and is probably more accurate and switched.
  // Also matches: https://www.researchgate.net/publication/287324762
  cp:=2416;
  annotation (Documentation(info="<html>
<p>Specific heat capacity of the salt LiF-BeF2 (67-33 mol %), FLiBe, in J/(kg.K):</p>
<p><code>cp = 2416</code></p>
<h4>Assumptions and limits</h4>
<ul>
<li>A constant, 0.577 cal/(g.K) measured at 700 &deg;C [Williams2006a, Table 7].</li>
<li>Only for the liquid, above 460 &deg;C.</li>
</ul>
<h4>References</h4>
<p>[Williams2006a] Williams, D. F., Toth, L. M. and Clarno, K. T. <i>Assessment of Candidate Molten Salt Coolants for the Advanced High-Temperature Reactor (AHTR)</i>. ORNL/TM-2006/12, 2006.</p>
</html>"));
end cp_T;
