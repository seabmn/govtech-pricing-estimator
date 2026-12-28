import { HttpInterceptorFn, HttpContextToken } from '@angular/common/http';
import { timeout, catchError, throwError } from 'rxjs';

export const REQUEST_TIMEOUT_MS = new HttpContextToken<number>(() => 10000);

export const timeoutInterceptor: HttpInterceptorFn = (req, next) => {
  const timeoutMs = req.context.get(REQUEST_TIMEOUT_MS) ?? 10000;
  return next(req).pipe(
    timeout(timeoutMs),
    catchError((err) => {
      return throwError(() => err);
    })
  );
};
