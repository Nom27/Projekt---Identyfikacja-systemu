function slad = RIV_slad(we)

global P_LS xt slad

y1 = we(2);
y2 = we(3);
u2 = we(4);
p_LS1 = we(5:7);

phi = [-y1; -y2; u2];
z = [-xt; u2]; %[-xt1; -xt2; ut2]

P_LS = P_LS - P_LS*(z*phi')*P_LS/(1+phi'*P_LS*z);

x = z'*p_LS1; %x(n)
xt = [x; xt(1)];
slad=trace(P_LS);

end