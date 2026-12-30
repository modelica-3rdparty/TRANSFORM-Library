within TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase;
function fRe2_WireWrappedRodBundle
  "f*Re^2 | Laminar, transition and turbulent | Hexagonal rod bundle with wire spacers | Cheng-Todreas"
  extends TRANSFORM.Icons.Function;
  input SI.ReynoldsNumber Re "Reynolds number";
  input Real C_lam "f*Re in laminar flow";
  input Real C_turb "f*Re^0.18 in turbulent flow";
  input SI.ReynoldsNumber Re_lam "End of laminar flow";
  input SI.ReynoldsNumber Re_turb "Begin of turbulent flow";
  output SItf.NonDim fRe2 "Friction factor*Re^2";
protected
  Real psi "0 at the end of laminar flow, 1 at the begin of turbulent flow";
  Real psi_root "Cube root of psi, smoothed near 0";
algorithm
  if Re <= Re_lam then
    fRe2 := C_lam*Re;
  elseif Re >= Re_turb then
    fRe2 := C_turb*Re^1.82;
  else
    psi := log(Re/Re_lam)/log(Re_turb/Re_lam);
    // psi^(1/3), but with a smooth start at psi = 0: its infinite slope there, and to a lesser degree a finite one, stops solvers
    psi_root := psi^2*((1 + 1e-4)/(psi^2 + 1e-4))^(5/6);
    fRe2 := C_lam*Re*(1 - psi)^(1/3)*(1 - psi^7) + C_turb*Re^1.82*psi_root;
  end if;
  annotation (Documentation(info="<html>
<p>Friction factor times the square of the Reynolds number of the flow along the rods of a hexagonal bundle with a wire wound around each rod, as in fast reactors: the correlation of Cheng and Todreas [Todreas1984] with the changes of 2018 [Chen2018].</p>
<h4>Equations</h4>
<pre>
f = C_lam/Re                                                   up to Re_lam = 320*10^(P/D - 1)
f = C_turb/Re^0.18                                             from Re_turb = 10^4*10^(0.7*(P/D - 1))
f = C_lam/Re*(1 - psi)^(1/3)*(1 - psi^7) + C_turb/Re^0.18*psi^(1/3)   between them
psi = log(Re/Re_lam)/log(Re_turb/Re_lam)
</pre>
<p><code>P/D</code> is the distance between the rod centers over the rod diameter.</p>
<h4>Use</h4>
<ul>
<li>The four coefficients come from <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Functions.TubesAndConduits.SinglePhase.coefficients_WireWrappedRodBundle\">coefficients_WireWrappedRodBundle</a>, for one kind of channel or the whole bundle. <code>Re</code> has the hydraulic diameter of the same channels.</li>
<li>In a pipe: <a href=\"modelica://TRANSFORM.Fluid.ClosureRelations.PressureLoss.Models.DistributedPipe_1D.SinglePhase_WireWrappedRodBundle\">SinglePhase_WireWrappedRodBundle</a>.</li>
</ul>
<h4>Assumptions and limits</h4>
<ul>
<li>For Reynolds numbers of 50 to 1000000.</li>
<li>The steep rise of the friction factor at the begin of the transition is rounded off, which gives less friction just above <code>Re_lam</code>: typically 3 to 7 %, and about 1 % at 1.1 times <code>Re_lam</code>. With wide gaps and a short lead (<code>pitch/D_rod</code> of 1.4, <code>lead/D_rod</code> of 8) it is up to 40 % and 6 %.</li>
<li>The regime follows from <code>Re</code>. The authors take the Reynolds number of the whole bundle for it, also for a single channel.</li>
</ul>
<h4>References</h4>
<p>[Todreas1984] Todreas, N. E., Cheng, S. K. and Basehore, K. <i>Coolant Mixing in LMFBR Rod Bundles and Outlet Plenum Mixing Transients</i>. Final report DOE/ET/37240-109FR, 1984. https://www.osti.gov/servlets/purl/6006053</p>
<p>[Chen2018] Chen, S. K., Chen, Y. M. and Todreas, N. E. <i>The upgraded Cheng and Todreas correlation for pressure drop in hexagonal wire-wrapped rod bundles</i>. Nuclear Engineering and Design 335, 2018, pp. 356-373.</p>
</html>"));
end fRe2_WireWrappedRodBundle;
