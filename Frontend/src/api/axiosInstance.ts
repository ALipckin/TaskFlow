import axios from 'axios';
import type { AxiosError } from 'axios';
import { API_URLS } from './apiUrls';

const axiosInstance = axios.create({
  baseURL: API_URLS.BASE_URL
});

axiosInstance.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
}, error => Promise.reject(error));

axiosInstance.interceptors.response.use(
  response => response,
  (error: AxiosError) => {
    if (error.response?.status === 401) {
      console.warn("401 Unauthorized");
    }
    return Promise.reject(error);
  }
);

export default axiosInstance;
