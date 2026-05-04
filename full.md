Comandos de uso diario                                                                              
                                                            
  # Levantar entorno de desarrollo                                                                    
  docker compose up -d                                      

  # Ver logs                                                                                          
  docker compose logs -f app
                                                                                                      
  # Consola Rails                                           
  docker compose exec app rails console

  # Correr generators (luego siempre correr esto para corregir permisos)                              
  docker compose exec app rails generate ...
  docker run --rm -v $(pwd):/rails busybox chown -R 1000:1000 /rails                                  
                                                            
  # Producción                                                                                        
  docker compose -f docker-compose.prod.yml up -d           
                                                                                                      
  Notas de puertos
                                                                                                      
  Como ya tenían servicios locales, los puertos del contenedor se mapearon a:                         
  - App: http://localhost:3001
  - DB: localhost:5435                