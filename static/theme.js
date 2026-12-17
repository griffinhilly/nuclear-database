/* Light/dark theme. Loaded in <head> so the page paints in the right theme.
   Starts from the reader's saved choice, else their system setting. */
(function(){
  var KEY='reg-theme',root=document.documentElement;
  function saved(){try{return localStorage.getItem(KEY)}catch(e){return null}}
  function system(){try{return matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light'}catch(e){return 'light'}}
  function apply(t){
    root.setAttribute('data-theme',t);
    var b=document.getElementById('theme-toggle');
    if(b){var d=t==='dark';b.setAttribute('aria-pressed',d?'true':'false');
      b.setAttribute('aria-label',d?'Switch to light mode':'Switch to dark mode');b.title=b.getAttribute('aria-label')}
    try{document.dispatchEvent(new CustomEvent('themechange',{detail:t}))}catch(e){}
  }
  apply(saved()||system());
  try{matchMedia('(prefers-color-scheme: dark)').addEventListener('change',function(e){if(!saved())apply(e.matches?'dark':'light')})}catch(e){}
  document.addEventListener('DOMContentLoaded',function(){
    var b=document.getElementById('theme-toggle');if(!b)return;
    apply(root.getAttribute('data-theme'));
    b.addEventListener('click',function(){
      var t=root.getAttribute('data-theme')==='dark'?'light':'dark';
      try{localStorage.setItem(KEY,t)}catch(e){}
      apply(t);
    });
  });
})();
