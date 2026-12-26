import { HttpInterceptorFn } from '@angular/common/http';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const activePersona = (typeof localStorage !== 'undefined' && localStorage.getItem('govtech_active_persona')) || 'CommercialDirector';
  
  const authReq = req.clone({
    setHeaders: {
      'X-Active-Persona': activePersona
    }
  });
  
  console.log('Request:', req.url, 'Persona:', activePersona);
  
  return next(authReq);
};
