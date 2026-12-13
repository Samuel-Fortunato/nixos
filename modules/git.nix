{
   flake.modules.homeManager.git =
      {
         config,
         lib,
         ...
      }:
      {
         programs = {
            git = {
               enable = true;

               settings = {
                  user.name = "Samuel-Fortunato";
                  user.email = "samff2006@gmail.com";

                  init.defaultBranch = "main";
                  push.useForceIfIncludes = true;
               };
            };

            delta = {
               enable = true;
               enableGitIntegration = true;
            };
         };
      };
}
