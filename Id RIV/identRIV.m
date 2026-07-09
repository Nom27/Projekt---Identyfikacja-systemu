function p_LS = identRIV(we)

global P_LS xt

y = we(1);
y1 = we(2);
y2 = we(3);
u2 = we(4);
p_LS1 = we(5:7);

phi = [-y1; -y2; u2];
z = [-xt; u2]; %[-xt1; -xt2; ut2]

P_LS = P_LS - P_LS*(z*phi')*P_LS/(1+phi'*P_LS*z);
k = P_LS*z;
epsilon = y - phi'*p_LS1;
p_LS = p_LS1 + k*epsilon;

x = z'*p_LS1; %x(n)
xt = [x; xt(1)];

end