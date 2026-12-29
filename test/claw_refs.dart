const kClawRefs = <String, String>{
  'claw1':
      '#include <bits/stdc++.h>\nusing namespace std;\nint main(){int n;cin>>n;int a=0,b=0,c=0,r=0;for(int i=0;i<n;i++){int x;cin>>x;a=b;b=c;c=x;if(i>=2&&b>a&&b>c)r++;}cout<<r;}',
  'claw2':
      '#include <bits/stdc++.h>\nusing namespace std;\nbool pr(int x){if(x<2)return false;int d=2;while(d*d<=x){if(x%d==0)return false;d++;}return true;}int main(){int n;cin>>n;int r=0;for(int p=2;p+2<=n;p++)if(pr(p)&&pr(p+2))r++;cout<<r;}',
  'claw3':
      '#include <bits/stdc++.h>\nusing namespace std;\nint a[1005];int main(){int n;cin>>n;for(int i=0;i<n;i++)cin>>a[i];int c=1,b=1;for(int i=1;i<n;i++){if(a[i]>a[i-1])c++;else c=1;if(c>b)b=c;}cout<<b;}',
  'claw4':
      '#include <bits/stdc++.h>\nusing namespace std;\nint sc(int x){int s=0;while(x>0){s+=x%10;x/=10;}return s;}bool pr(int x){if(x<2)return false;for(int d=2;d*d<=x;d++)if(x%d==0)return false;return true;}int a[1005];int main(){int n;cin>>n;int r=0;for(int i=0;i<n;i++){cin>>a[i];if(pr(sc(a[i])))r++;}cout<<r;}',
  'claw5':
      '#include <bits/stdc++.h>\nusing namespace std;\nint a[1005];int main(){int n;cin>>n;for(int i=0;i<n;i++)cin>>a[i];sort(a,a+n);int m=a[1]-a[0];for(int i=1;i<n;i++)m=min(m,a[i]-a[i-1]);int c=0;for(int i=1;i<n;i++)if(a[i]-a[i-1]==m)c++;cout<<m<<" "<<c;}',
  'claw6':
      '#include <bits/stdc++.h>\nusing namespace std;\nint main(){string s;cin>>s;vector<char> st;int d=0;for(char c:s){if(c==\'(\'||c==\'[\'){st.push_back(c);d=max(d,(int)st.size());}else{if(st.empty()){cout<<"NO";return 0;}char t=st.back();st.pop_back();if((c==\')\'&&t!=\'(\')||(c==\']\'&&t!=\'[\')){cout<<"NO";return 0;}}}if(!st.empty())cout<<"NO";else cout<<"SI "<<d;}',
  'claw7':
      '#include <bits/stdc++.h>\nusing namespace std;\nlong long p[200005];int main(){int n,k;cin>>n>>k;for(int i=1;i<=n;i++){long long x;cin>>x;p[i]=p[i-1]+x;}long long b=0;for(int i=k;i<=n;i++)b=max(b,p[i]-p[i-k]);cout<<b;}',
  'claw8':
      '#include <bits/stdc++.h>\nusing namespace std;\nint main(){int n;cin>>n;vector<pair<int,int>> v(n);for(auto&p:v)cin>>p.second>>p.first;sort(v.begin(),v.end());int e=-1,r=0;for(auto&p:v)if(p.second>=e){r++;e=p.first;}cout<<r;}',
  'claw9':
      '#include <bits/stdc++.h>\nusing namespace std;\nlong long d[100005];int main(){int n;cin>>n;for(int i=1;i<=n;i++){long long x;cin>>x;d[i]=max(d[i-1],(i>=2?d[i-2]:0)+x);}cout<<d[n];}',
  'claw10':
      '#include <bits/stdc++.h>\nusing namespace std;\nint main(){int f,c;cin>>f>>c;vector<string> g(f);for(auto&s:g)cin>>s;vector<vector<int>> d(f,vector<int>(c,-1));queue<pair<int,int>> q;q.push({0,0});d[0][0]=0;int dx[4]={1,-1,0,0},dy[4]={0,0,1,-1};while(!q.empty()){auto [x,y]=q.front();q.pop();for(int k=0;k<4;k++){int a=x+dx[k],b=y+dy[k];if(a<0||b<0||a>=f||b>=c||g[a][b]==\'#\'||d[a][b]!=-1)continue;d[a][b]=d[x][y]+1;q.push({a,b});}}cout<<d[f-1][c-1];}',
  'claw11':
      '#include <bits/stdc++.h>\nusing namespace std;\nint n,k;vector<long long> a;bool ok(long long d){int c=1;long long l=a[0];for(int i=1;i<n;i++)if(a[i]-l>=d){c++;l=a[i];}return c>=k;}int main(){cin>>n>>k;a.resize(n);for(auto&x:a)cin>>x;sort(a.begin(),a.end());long long lo=1,hi=1000000000;while(lo<hi){long long m=(lo+hi+1)/2;if(ok(m))lo=m;else hi=m-1;}cout<<lo;}',
};
