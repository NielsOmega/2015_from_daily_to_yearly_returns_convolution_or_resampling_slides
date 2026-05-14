%% Simulation in Fractals
% Compare different simulations techniques in order to get lower frequency
% densities from daily data. The classic is to simulate daily returns for
% each day and then convolute the return trajectories. This leads
% inevitable to Gaussian returns, coming from the CLT. Instead, the
% rescaling simulation methods normalizes the daily returns to F(0,1) and
% then rescales the distribution with scaled first two moments from lower frequencies.
% A multifrequency resampling method is evaluated.
%
% Subsequently, we compare the simulated distribution from daily data with
% the realized low frequency distribution.


%% Init

clear;clc;

%set global commands for font size and line width
size_font=12;
size_line=2;

set(0,'DefaultAxesFontSize',size_font,'DefaultTextFontSize',size_font);
set(0,'defaultlinelinewidth',size_line)

% reset rngs before running
rng(1)

%% Scaling up the frequency

f=5;

%% Empirical returns

% series
    % 1 = for short data set from 2008-1015
    % 2 = for long data set from 1985-2015
series=2;

if series==1

load data_daily.mat
assets(40)
prices=data_daily{40}(:,5);

else
    
load prices.mat

end

prices_f=prices(1:f:end);
ret=price2ret(prices);
ret_f=price2ret(prices_f);

stats(ret)
stats(ret_f)

%% Normalized Returns

ret_norm=(ret-mean(ret))./std(ret);

stats(ret_norm)


%% Rescaled Returns

mu_f=mean(ret)*f;
sigma_f=std(ret)*sqrt(f);

ret_scale=(ret_norm.*sigma_f)+mu_f;

stats(ret_scale)

%% Rescaled frequency mixing

ret_1=ret;

c=0; % counter
for i=1:2:length(ret)-1
c=c+1;
ret_2(c,:)=sum(ret(i:i+1,:));
end
%{
c=0; % counter
for i=1:3:length(ret)-2
c=c+1;
ret_3(c,:)=sum(ret(i:i+2,:));
end

c=0; % counter
for i=1:4:length(ret)-3
c=c+1;
ret_4(c,:)=sum(ret(i:i+3,:));
end

c=0; % counter
for i=1:5:length(ret)-4
c=c+1;
ret_5(c,:)=sum(ret(i:i+4,:));
end
%}
% frequency mixing
ret_res=[ret_1;ret_2];%;ret_3];%;ret_4;ret_5];
stats(ret_res)

ret_res_norm=(ret-mean(ret_res))./std(ret_res);

ret_res_scale=(ret_res_norm.*sigma_f)+mu_f;
stats(ret_res_scale)

%% Convolution

for i=1:f
perm(:,i)=randperm(length(ret),length(ret))';
ret_perm(:,i)=ret(perm(:,i));
end
ret_conv=ret_perm(:,1);
for i=2:f
    ret_conv=ret_conv+ret_perm(:,i);
end

[~,s]=stats(ret_conv);


%% Surf (with loop)
%{

for f=2:1:50
[k(:,f-1),t(:,f-1)]=sskernel(ret_scale);
end

surf(k)
xlabel('Frequency, scaled-up to')
ylabel('Möp')
zlabel('Density')
ylim([500 800])

%}

%% Kernel
subplot(2,1,1)
[k1,t1]=sskernel(ret_f);plot(t1,k1);hold all;
%sskernel(ret_norm);
[k2,t2]=sskernel(ret_scale);plot(t2,k2)
[k3,t3]=sskernel(ret_conv);plot(t3,k3)
[k4,t4]=sskernel(ret_res_scale);plot(t4,k4)
ylim([0 max(k2)+4]);xlim([-0.5 0.5])
xlabel('Log-return');ylabel('Frequency')
legend('Empirical','Rescaling','Convolution','Resampling')
title('Kernel Density Estimates')

%% Logkernel
subplot(2,1,2)
scale=0.1;
semilogy(t1,k1+scale);hold all;
semilogy(t2,k2+scale);
semilogy(t3,k3+scale);
semilogy(t4,k4+scale);
xlim([-0.5 0.5])
xlabel('Return');ylabel('Log-Density')
legend('Empirical','Rescaling','Convolution','Resampling')
xlabel('Log-return');ylabel('Log-Frequency')
title('Kernel Density Estimates on log-scale')


%% Histogram
%{
a=figure()
range=-1:0.01:1;
[k1,t1]=histc(ret_f,range);stairs(range,k1);hold all;
%sskernel(ret_norm);
[k2,t2]=histc(ret_scale,range);stairs(range,k2);hold all;
[k3,t3]=histc(ret_nonpara,range);stairs(range,k3);hold all;
legend('Empirical','Resampling','Convolution')

%}

%% Histogram for low freqency
%{
hist(ret_f,20)
xlabel('Log-returns');ylabel('Frequency')
title('Histogram of yearly log-returns of the S&P 500 from 1985-2015')
%}