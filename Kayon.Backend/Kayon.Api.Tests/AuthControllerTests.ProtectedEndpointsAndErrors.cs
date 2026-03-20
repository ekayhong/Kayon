using Kayon.Api.Controllers;
using Kayon.Api.DTOs;
using Kayon.Api.Services;
using Microsoft.AspNetCore.Mvc;
using Moq;
using Xunit;
using System.Threading.Tasks;
using Microsoft.Extensions.Options;
using Kayon.Api.Configurations;
using Microsoft.Extensions.Logging;
using Kayon.Api.Models;

namespace Kayon.Api.Tests
{
    public class AuthControllerProtectedEndpointsAndErrorsTests
    {
        private readonly Mock<IUserService> _userServiceMock;
        private readonly Mock<IOptions<JwtSettings>> _jwtSettingsMock;
        private readonly Mock<ILogger<AuthController>> _loggerMock;
        private readonly AuthController _controller;

        public AuthControllerProtectedEndpointsAndErrorsTests()
        {
            _userServiceMock = new Mock<IUserService>();
            _jwtSettingsMock = new Mock<IOptions<JwtSettings>>();
            _jwtSettingsMock.Setup(x => x.Value).Returns(new JwtSettings { ExpirationInMinutes = 60, RefreshTokenExpirationInDays = 7 });
            _loggerMock = new Mock<ILogger<AuthController>>();
            _controller = new AuthController(_userServiceMock.Object, _jwtSettingsMock.Object, _loggerMock.Object);
        }

        // Les méthodes GetCurrentUser et gestion des claims doivent être adaptées selon la logique réelle du contrôleur
        [Fact]
        public async Task Login_WithMalformedRequest_ReturnsBadRequest()
        {
            var request = new LoginRequestDto { Email = null, Password = null };
            // Simule une validation côté contrôleur
            _controller.ModelState.AddModelError("Email", "Required");

            var result = await _controller.Login(request);

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var badRequest = Assert.IsType<BadRequestObjectResult>(actionResult.Result);
        }

        [Fact]
        public async Task Login_WhenServiceThrowsException_ReturnsStatusCode500()
        {
            var request = new LoginRequestDto { Email = "test@example.com", Password = "password" };
            _userServiceMock.Setup(s => s.ValidateCredentialsAsync(request.Email, request.Password)).ThrowsAsync(new System.Exception("DB error"));

            var result = await _controller.Login(request);

            var actionResult = Assert.IsType<ActionResult<ApiResponseDto<LoginResponseDto>>>(result);
            var statusCodeResult = Assert.IsType<ObjectResult>(actionResult.Result);
            Assert.Equal(500, statusCodeResult.StatusCode);
        }
    }
}
